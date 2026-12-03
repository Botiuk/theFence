# frozen_string_literal: true

class DeletedChatsController < ApplicationController
  before_action :set_deleted_chat, only: :destroy
  authorize_resource

  def create
    @deleted_chat = DeletedChat.new(deleted_chat_params)
    if @deleted_chat.save
      chat = Chat.find(@deleted_chat.chat_id)
      chat.update(chat_status: 'archived')
      redirect_to my_chats_path(filter: 'admin'), notice: t('notice.create.deleted_chat')
    else
      render :new, status: :unprocessable_content
    end
  end

  def destroy
    chat = Chat.find(@deleted_chat.chat_id)
    chat.update(chat_status: 'active')
    @deleted_chat.destroy
    redirect_to chat_path(chat), notice: t('notice.destroy.deleted_chat')
  end

  private

  def set_deleted_chat
    @deleted_chat = DeletedChat.find(params.expect(:id))
  end

  def deleted_chat_params
    params.expect(deleted_chat: :chat_id)
  end
end
