# frozen_string_literal: true

class DeletedChat < ApplicationRecord
  belongs_to :chat

  validates :chat_id, uniqueness: true
end
