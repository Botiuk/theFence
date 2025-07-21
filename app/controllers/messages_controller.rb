# frozen_string_literal: true

class MessagesController < ApplicationController
  before_action :set_message, only: %i[show destroy]
  authorize_resource

  def show
    @chat_user = ChatUser.where(chat_id: @message.chat_id, user_id: @message.user_id).first
    @private_chat = PrivateChat.where(user_send_id: current_user.id, user_received_id: @message.user_id)
                               .or(PrivateChat.where(user_send_id: @message.user_id, user_received_id: current_user.id))
                               .first
  end

  def create
    @message = Message.new(message_params)
    @message.user_id = current_user.id
    @message.save
    @chat = Chat.find(@message.chat_id)
    redirect_back(fallback_location: chat_path(@chat))
  end

  def destroy
    @chat = Chat.find(@message.chat_id)
    @message.destroy
    redirect_to chat_path(@chat), notice: t('notice.destroy.message')
  end

  private

  def set_message
    @message = Message.find(params[:id])
  end

  def message_params
    params.expect(message: %i[chat_id user_id message_text])
  end
end
