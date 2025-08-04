# frozen_string_literal: true

class PrivateChat < ApplicationRecord
  belongs_to :user_send, class_name: 'User'
  belongs_to :user_received, class_name: 'User'
  has_many :private_chat_messages, dependent: nil

  enum :send_user_status, { send_active: 0, received_block: 1 }, default: :send_active
  enum :received_user_status, { invite_private_chat: 0, received_active: 1, send_block: 2 },
       default: :invite_private_chat

  validates_with PrivateChatValidator

  scope :private_chats_ordered, -> { order(:received_user_status, :send_user_status) }

  def self.search(search, user_id)
    user_ids = User.where('lower(email) LIKE lower(?)', "%#{search}%").where.not(id: user_id).ids
    PrivateChat.includes(:user_send, :user_received).where(user_send_id: user_id, user_received: user_ids)
               .or(PrivateChat.includes(:user_send, :user_received)
                              .where(user_send_id: user_ids, user_received_id: user_id))
               .private_chats_ordered
  end

  def self.all_user_private_chat(user_id)
    PrivateChat.includes(:user_send, :user_received).where(user_send_id: user_id)
               .or(PrivateChat.includes(:user_send, :user_received)
                               .where(user_received_id: user_id)).private_chats_ordered
  end
end
