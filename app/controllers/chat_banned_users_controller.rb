# frozen_string_literal: true

class ChatBannedUsersController < ApplicationController
  before_action :set_chat_banned_user, only: :destroy
  authorize_resource

  def index
    if params[:chat_id].present?
      @chat = Chat.find(params.expect(:chat_id))
      chat_user = ChatUser.where(chat_id: @chat.id, user_id: current_user.id,
                                 user_role_in_chat: %w[chat_admin chat_moderator]).last
      if chat_user.present?
        @q = ChatBannedUser.includes(:banned_user, :who_banned).where(chat_id: @chat.id).ransack(params[:q])
        @pagy, @chat_banned_users = pagy(@q.result(distinct: true), limit: 30)
      else
        redirect_to root_path, alert: t('alert.cancan_access_denied')
      end
    else
      redirect_to chats_path
    end
  end

  def new
    if params[:chat_id].present? && params[:banned_user_id].present?
      @chat = Chat.find(params.expect(:chat_id))
      @banned_user = User.find(params.expect(:banned_user_id))
      @chat_banned_user = ChatBannedUser.new
    else
      redirect_to chats_path
    end
  end

  def create
    @chat_banned_user = ChatBannedUser.new(chat_banned_user_params)
    @chat_banned_user.who_banned_id = current_user.id
    @chat = Chat.find(@chat_banned_user.chat_id)
    @banned_user = User.find(@chat_banned_user.banned_user_id)
    if @chat_banned_user.save
      Message.where(chat_id: @chat_banned_user.chat_id, user_id: @chat_banned_user.banned_user_id).find_each(&:destroy)
      redirect_to chat_path(@chat), notice: t('notice.create.chat_banned_user')
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    chat = Chat.find(@chat_banned_user.chat_id)
    @chat_banned_user.destroy
    redirect_to chat_path(chat), notice: t('notice.destroy.chat_banned_user')
  end

  private

  def set_chat_banned_user
    @chat_banned_user = ChatBannedUser.find(params.expect(:id))
  end

  def chat_banned_user_params
    params.expect(chat_banned_user: %i[chat_id banned_user_id who_banned_id why_banned])
  end
end
