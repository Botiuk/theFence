# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, :main

    return if user.blank?

    can %i[index create], Channel
    can %i[update destroy channel_users], Channel do |channel|
      ChannelUser.where(channel_id: channel.id, user_role_in_channel: 'channel_admin').pluck(:user_id).include?(user.id)
    end
    can :show, Channel do |channel|
      ChannelUser.where(channel_id: channel.id).pluck(:user_id).include?(user.id)
    end
    can %i[create destroy], ChannelUser do |channel_user|
      channel_user.user_id == user.id
    end
    can :update, ChannelUser do |channel_user|
      ChannelUser.where(channel_id: channel_user.channel_id,
                        user_role_in_channel: 'channel_admin').pluck(:user_id).include?(user.id)
    end
    can :create, Message do |message|
      ChannelUser.where(channel_id: message.channel_id).pluck(:user_id).include?(user.id)
    end
    can :destroy, Message do |message|
      ChannelUser.where(channel_id: message.channel_id, user_role_in_channel: %w[channel_admin channel_moderator])
                 .pluck(:user_id).include?(user.id)
    end

    return unless user.admin?

    can :manage, Channel
  end
end
