# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, :main

    return if user.blank?

    can %i[index create my_chats chat_archived_messages], Chat
    can :update, Chat do |chat|
      chat.active? && ChatUser.where(chat_id: chat.id, user_role_in_chat: 'chat_admin')
                              .pluck(:user_id).include?(user.id)
    end
    can :show, Chat do |chat|
      chat.active? && ChatUser.where(chat_id: chat.id).pluck(:user_id).include?(user.id)
    end
    cannot :show, Chat do |chat|
      ChatBannedUser.where(chat_id: chat.id).pluck(:banned_user_id).include?(user.id)
    end
    can :index, ChatUser
    can %i[create destroy], ChatUser do |chat_user|
      chat_user.user_id == user.id
    end
    can :update, ChatUser do |chat_user|
      ChatUser.where(chat_id: chat_user.chat_id,
                     user_role_in_chat: 'chat_admin').pluck(:user_id).include?(user.id)
    end
    can %i[create show], Message do |message|
      ChatUser.where(chat_id: message.chat_id).pluck(:user_id).include?(user.id)
    end
    can :destroy, Message do |message|
      ChatUser.where(chat_id: message.chat_id, user_role_in_chat: %w[chat_admin chat_moderator])
              .pluck(:user_id).include?(user.id)
    end
    can %i[create update destroy], ChatInvite do |chat_invite|
      ChatUser.where(chat_id: chat_invite.chat_id,
                     user_role_in_chat: 'chat_admin').pluck(:user_id).include?(user.id)
    end
    can :index, ChatBannedUser
    can %i[create destroy], ChatBannedUser do |chat_banned_user|
      ChatUser.where(chat_id: chat_banned_user.chat_id, user_role_in_chat: %w[chat_admin chat_moderator])
              .pluck(:user_id)
              .include?(user.id) && ChatUser.where(chat_id: chat_banned_user.chat_id, user_role_in_chat: 'chat_user')
                                            .pluck(:user_id).include?(chat_banned_user.banned_user_id)
    end
    can %i[read create update private_chat_archived_messages], PrivateChat do |private_chat|
      private_chat.user_send_id == user.id || private_chat.user_received_id == user.id
    end
    can :destroy, PrivateChat do |private_chat|
      private_chat.user_send_id == user.id && private_chat.invite_private_chat?
    end
    can :create, PrivateChatMessage
    can %i[create destroy], DeletedChat do |deleted_chat|
      ChatUser.where(chat_id: deleted_chat.chat_id, user_role_in_chat: 'chat_admin').pluck(:user_id)
              .include?(user.id)
    end
    return unless user.admin?

    can %i[read update], Chat, &:public_chat?
  end
end
