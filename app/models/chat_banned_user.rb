# frozen_string_literal: true

class ChatBannedUser < ApplicationRecord
  belongs_to :chat
  belongs_to :banned_user, class_name: 'User'
  belongs_to :who_banned, class_name: 'User'

  validates :why_banned, presence: true

  def self.ransackable_attributes(_auth_object = nil)
    %w[banned_user_id chat_id who_banned_id why_banned]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[banned_user chat who_banned]
  end
end
