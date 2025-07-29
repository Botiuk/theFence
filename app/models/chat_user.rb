# frozen_string_literal: true

class ChatUser < ApplicationRecord
  belongs_to :chat
  belongs_to :user

  enum :user_role_in_chat, { chat_user: 0, chat_admin: 1, chat_moderator: 2 }, default: :chat_user

  validates :user_id, uniqueness: { scope: :chat_id }

  def self.ransackable_attributes(_auth_object = nil)
    %w[chat_id user_id user_role_in_chat]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[chat user]
  end
end
