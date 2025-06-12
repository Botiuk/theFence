# frozen_string_literal: true

class Message < ApplicationRecord
  belongs_to :chat
  belongs_to :user

  validates :message_text, presence: true

  after_commit :broadcast_chat

  def broadcast_chat
    broadcast_append_to(
      [chat, 'messages'],
      target: 'messages',
      partial: 'messages/message',
      locals: { message: self }
    )
  end
end
