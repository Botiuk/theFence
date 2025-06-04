# frozen_string_literal: true

class Message < ApplicationRecord
  belongs_to :channel
  belongs_to :user

  validates :message_text, presence: true
end
