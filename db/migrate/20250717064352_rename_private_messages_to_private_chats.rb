# frozen_string_literal: true

class RenamePrivateMessagesToPrivateChats < ActiveRecord::Migration[8.0]
  def change
    rename_table :private_messages, :private_chats
  end
end
