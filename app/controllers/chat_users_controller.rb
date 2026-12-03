# frozen_string_literal: true

class ChatUsersController < ApplicationController
  before_action :set_chat_user, only: %i[update destroy]
  authorize_resource

  def index
    if params[:chat_id].present?
      @chat = Chat.find(params.expect(:chat_id))
      chat_user = ChatUser.where(chat_id: @chat.id, user_id: current_user.id,
                                 user_role_in_chat: %w[chat_admin chat_moderator]).last
      if chat_user.present?
        @q = ChatUser.includes(:user, :chat).where(chat_id: @chat.id)
                     .order(user_role_in_chat: :desc).ransack(params[:q])
        @pagy, @chat_users = pagy(@q.result(distinct: true), limit: 30)
        @banned_in_chat_users = ChatBannedUser.where(chat_id: @chat.id).pluck(:banned_user_id)
      else
        redirect_to root_path, alert: t('alert.cancan_access_denied')
      end
    else
      redirect_to chats_path
    end
  end

  def new
    if params[:chat_id].present?
      @chat = Chat.find(params.expect(:chat_id))
      user_in_chat = ChatUser.where(user_id: current_user.id, chat_id: params[:chat_id]).last
      if user_in_chat.present?
        redirect_to @chat, notice: t('notice.chat_user_exist')
      elsif @chat.invite_type == 'with_invite'
        check_invite
      else
        @chat_user = ChatUser.new
      end
    else
      redirect_to chats_path
    end
  end

  def create
    @chat_user = ChatUser.new(chat_user_params)
    @chat_user.user_id = current_user.id
    @chat = Chat.find(@chat_user.chat_id)
    if @chat.invite_type == 'with_invite'
      return if @chat_user.invite_key.blank?

      chat_invite = ChatInvite.where(invite_key: @chat_user.invite_key, chat_id: @chat_user.chat_id).last
      return if chat_invite.blank?

    end
    if @chat_user.save
      redirect_to chat_path(@chat), notice: t('notice.create.chat_user')
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @chat_user.update(chat_user_params)
      redirect_to chat_user_path(id: @chat_user.chat_id), notice: t('notice.update.chat_user')
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @chat_user.destroy
    redirect_to chats_path, notice: t('notice.destroy.chat_user')
  end

  private

  def check_invite
    if params[:invite_key].present?
      chat_invite = ChatInvite.where(invite_key: params[:invite_key], chat_id: params[:chat_id]).last
      if chat_invite.present?
        @chat_user = ChatUser.new
      else
        redirect_to chats_path, alert: t('alert.chat_user.wrong_invite')
      end
    else
      redirect_to chats_path, alert: t('alert.chat_user.need_invite')
    end
  end

  def set_chat_user
    @chat_user = ChatUser.find(params.expect(:id))
  end

  def chat_user_params
    params.expect(chat_user: %i[chat_id user_id user_role_in_chat invite_key])
  end
end
