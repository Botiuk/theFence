# frozen_string_literal: true

class MainController < ApplicationController
  skip_before_action :authenticate_user!, only: :index
  authorize_resource class: false

  def index
    return unless user_signed_in?

    @admin_chats = Chat.includes(:chat_users)
                       .where(chat_users: { user_id: current_user.id, user_role_in_chat: 'chat_admin' }).order(:name)
    @moderator_chats = Chat.includes(:chat_users)
                           .where(chat_users: { user_id: current_user.id, user_role_in_chat: 'chat_moderator' })
                           .order(:name)
    @user_chats = Chat.includes(:chat_users)
                      .where(chat_users: { user_id: current_user.id, user_role_in_chat: 'chat_user' }).order(:name)
    @user_banned_in_chats = ChatBannedUser.where(banned_user_id: current_user.id).pluck(:chat_id)
  end
end
