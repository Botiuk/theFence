# frozen_string_literal: true

class PrivateChatMessage < ApplicationRecord
  belongs_to :private_chat
  belongs_to :user

  validates :message_text, presence: true

  validates_with PrivateChatMessageValidator
end
