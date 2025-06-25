# frozen_string_literal: true

class MessagesController < ApplicationController
  before_action :set_message, only: %i[show destroy]
  authorize_resource

  def show; end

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
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def message_params
    params.expect(message: %i[chat_id user_id message_text])
  end
end
