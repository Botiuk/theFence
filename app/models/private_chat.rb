# frozen_string_literal: true

class PrivateChat < ApplicationRecord
  belongs_to :user_send, class_name: 'User'
  belongs_to :user_received, class_name: 'User'
  has_many :private_chat_messages, dependent: nil
  enum :send_user_status, { create_private_chat: 0, send_active: 1, received_block: 2 }, default: :create_private_chat
  enum :received_user_status, { invite_private_chat: 0, received_active: 1, send_block: 2 },
       default: :invite_private_chat

  validates_with PrivateChatValidator
end
