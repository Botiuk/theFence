# frozen_string_literal: true

class ChatUsersController < ApplicationController
  before_action :set_chat_user, only: %i[update destroy]
  authorize_resource

  def new
    @chat = Chat.find(params[:chat_id])
    user_in_chat = ChatUser.where(user_id: current_user.id, chat_id: params[:chat_id]).first
    if user_in_chat.present?
      redirect_to @chat, notice: t('notice.chat_user_exist')
    else
      @chat_user = ChatUser.new
    end
  end

  def create
    @chat = Chat.find(params[:chat_id])
    chat_invite = ChatInvite.where(invite_key: params[:invite_key]).first if params[:invite_key].present?
    return if @chat.invite_type == 'with_invite' && params[:invite_key].blank?

    return if @chat.invite_type == 'with_invite' && chat_invite.chat_id != params[:chat_id]

    @chat_user = ChatUser.new(chat_user_params)
    @chat_user.user_id = current_user.id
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
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def chat_user_params
    params.expect(chat_user: %i[chat_id user_id user_role_in_chat])
  end
end
