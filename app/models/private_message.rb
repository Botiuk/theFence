# frozen_string_literal: true

class PrivateMessage < ApplicationRecord
  belongs_to :user_send, class_name: 'User'
  belongs_to :user_received, class_name: 'User'

  validates :message_text, presence: true
end
