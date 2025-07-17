# frozen_string_literal: true

class RemoveMessageTextFromPrivateChats < ActiveRecord::Migration[8.0]
  def change
    remove_column :private_chats, :message_text, :string
  end
end
