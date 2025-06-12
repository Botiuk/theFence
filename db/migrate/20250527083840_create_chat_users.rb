# frozen_string_literal: true

class CreateChatUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :chat_users do |t|
      t.references :chat, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :user_role_in_chat, null: false, default: 0

      t.timestamps
    end
    add_index :chat_users, %i[user_id chat_id], unique: true
  end
end
