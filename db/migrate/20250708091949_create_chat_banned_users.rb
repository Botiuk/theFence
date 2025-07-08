# frozen_string_literal: true

class CreateChatBannedUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :chat_banned_users do |t|
      t.references :chat, null: false, foreign_key: true
      t.references :banned_user, null: false
      t.references :who_banned, null: false
      t.string :why_banned, null: false

      t.timestamps
    end
    add_foreign_key :chat_banned_users, :users, column: :banned_user_id
    add_foreign_key :chat_banned_users, :users, column: :who_banned_id
  end
end
