# frozen_string_literal: true

class PrivateChat < ApplicationRecord
  belongs_to :user_send, class_name: 'User'
  belongs_to :user_received, class_name: 'User'
  has_many :private_chat_messages, dependent: nil

  enum :send_user_status, { send_active: 0, received_block: 1 }, default: :send_active
  enum :received_user_status, { invite_private_chat: 0, received_active: 1, send_block: 2 },
       default: :invite_private_chat

  validates_with PrivateChatValidator

  def self.ransackable_attributes(_auth_object = nil)
    %w[user_received_id user_send_id]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[private_chat_messages user_received user_send]
  end
end
