# frozen_string_literal: true

class ChatUsersController < ApplicationController
  before_action :set_chat_user, only: %i[update destroy]
  authorize_resource

  def create
    @chat_user = ChatUser.new(chat_user_params)
    @chat_user.user_id = current_user.id
    if @chat_user.save
      @chat = Chat.find(@chat_user.chat_id)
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
