# frozen_string_literal: true

class DeletedChatJob < ApplicationJob
  queue_as :default

  def perform
    deleted_chats_ids = DeletedChat.where(created_at: ...(DateTime.current - 30.days)).pluck(:chat_id)
    chats = Chat.where(id: deleted_chats_ids)
    chats.each(&:destroy)
  end
end
