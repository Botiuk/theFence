# frozen_string_literal: true

class MainController < ApplicationController
  skip_before_action :authenticate_user!, only: :index
  authorize_resource class: false

  def index
    return if user_signed_in?

    @pagy, @chats = pagy(Chat.includes(:chat_users)
                             .where(chat_type: 'public_chat', invite_type: 'free', chat_status: 'active')
                             .order(:name), limit: 30)
    @user_banned_in_chats = []
  end
end
