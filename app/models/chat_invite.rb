# frozen_string_literal: true

class ChatInvite < ApplicationRecord
  belongs_to :chat

  validates :invite_key, presence: true
end
