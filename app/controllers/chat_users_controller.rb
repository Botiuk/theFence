# frozen_string_literal: true

class ChatUsersController < ApplicationController
  before_action :set_chat_user, only: %i[update destroy]
  authorize_resource

  def new
    if params[:chat_id].present?
      @chat = Chat.find(params[:chat_id])
      user_in_chat = ChatUser.where(user_id: current_user.id, chat_id: params[:chat_id]).last
      if user_in_chat.present?
        redirect_to @chat, notice: t('notice.chat_user_exist')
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

      chat_invite = ChatInvite.where(invite_key: @chat_user.invite_key).last
      return if chat_invite.blank? || chat_invite.chat_id != @chat_user.chat_id

    end
    if @chat_user.save
      redirect_to chat_path(@chat), notice: t('notice.create.chat_user')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @chat_user.update(chat_user_params)
      redirect_to chat_user_path(id: @chat_user.chat_id), notice: t('notice.update.chat_user')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @chat_user.destroy
    redirect_to chats_path, notice: t('notice.destroy.chat_user')
  end

  private

  def set_chat_user
    @chat_user = ChatUser.find(params[:id])
  end

  def chat_user_params
    params.expect(chat_user: %i[chat_id user_id user_role_in_chat invite_key])
  end
end
