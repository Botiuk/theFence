# frozen_string_literal: true

class ChatUser < ApplicationRecord
  belongs_to :chat
  belongs_to :user

  enum :user_role_in_chat, { chat_user: 0, chat_admin: 1, chat_moderator: 2 }, default: :chat_user

  validates :user_id, uniqueness: { scope: :chat_id }
end
