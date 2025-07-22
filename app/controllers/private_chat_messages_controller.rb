# frozen_string_literal: true

class PrivateChatMessagesController < ApplicationController
  authorize_resource

  def create
    @private_chat_message = PrivateChatMessage.new(private_chat_message_params)
    @private_chat_message.user_id = current_user.id
    @private_chat_message.save
    @private_chat = PrivateChat.find(@private_chat_message.private_chat_id)
    redirect_back(fallback_location: private_chat_path(@private_chat))
  end

  private

  def private_chat_message_params
    params.expect(private_chat_message: %i[private_chat_id user_id message_text])
  end
end
