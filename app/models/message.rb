# frozen_string_literal: true

class Message < ApplicationRecord
  belongs_to :channel
  belongs_to :user

  validates :message_text, presence: true

  after_commit :broadcast_channel

  def broadcast_channel
    broadcast_append_to(
      [channel, 'messages'],
      target: 'messages',
      partial: 'messages/message',
      locals: { message: self }
    )
  end
end
