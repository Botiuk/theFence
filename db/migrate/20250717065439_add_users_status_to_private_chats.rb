# frozen_string_literal: true

class AddUsersStatusToPrivateChats < ActiveRecord::Migration[8.0]
  def change
    change_table :private_chats, bulk: true do |t|
      t.integer :send_user_status, null: false, default: 0
      t.integer :received_user_status, null: false, default: 0
    end
  end
end
