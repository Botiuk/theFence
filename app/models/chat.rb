# frozen_string_literal: true

class Chat < ApplicationRecord
  has_many :chat_users, dependent: :destroy
  has_many :messages, dependent: :destroy
  has_one :chat_invite, dependent: :destroy
  has_many :chat_banned_users, dependent: :destroy
  has_one :deleted_chat, dependent: nil

  enum :chat_type, { public_chat: 0, private_chat: 1 }, default: :public_chat
  enum :invite_type, { free: 0, with_invite: 1 }, default: :free
  enum :message_type, { with_author: 0, anonimus: 1 }, default: :with_author
  enum :chat_status, { active: 0, banned: 1, archived: 2 }, default: :active

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates_with ChatValidator

  scope :chats_ordered, -> { order(:invite_type, :message_type, :chat_status, :name) }

  def self.ransackable_attributes(_auth_object = nil)
    %w[name description]
  end

  def self.filter_chats(user_id, user_role)
    Chat.includes(:chat_users, :deleted_chat, :chat_banned_users)
        .where(chat_users: { user_id: user_id, user_role_in_chat: user_role })
        .chats_ordered
  end

  def self.filter_chats_search(user_id, user_role, search)
    chat_ids = Chat.where('lower(name) LIKE lower(?)', "%#{search}%").ids
    Chat.includes(:chat_users, :deleted_chat, :chat_banned_users)
        .where(chat_users: { user_id: user_id, user_role_in_chat: user_role }, id: chat_ids)
        .chats_ordered
  end
end
