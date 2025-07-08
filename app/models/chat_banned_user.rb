# frozen_string_literal: true

class ChatBannedUser < ApplicationRecord
  belongs_to :chat
  belongs_to :banned_user, class_name: 'User'
  belongs_to :who_banned, class_name: 'User'

  validates :why_banned, presence: true
end
