# frozen_string_literal: true

class PrivateChatMessage < ApplicationRecord
  belongs_to :private_chat
  belongs_to :user

  validates :message_text, presence: true

  validates_with PrivateChatMessageValidator

  after_commit :broadcast_private_chat

  def broadcast_private_chat
    broadcast_append_to(
      [private_chat, 'private_chat_messages'],
      target: 'private_chat_messages',
      partial: 'private_chat_messages/private_chat_message',
      locals: { private_chat_message: self }
    )
  end
end
