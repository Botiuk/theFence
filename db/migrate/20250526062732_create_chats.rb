# frozen_string_literal: true

class CreateChats < ActiveRecord::Migration[8.0]
  def change
    create_table :chats do |t|
      t.string :name, null: false
      t.text :description
      t.integer :chat_type, null: false, default: 0
      t.integer :invite_type, null: false, default: 0
      t.integer :message_type, null: false, default: 0
      t.integer :chat_status, null: false, default: 0

      t.timestamps
    end
    add_index :chats, 'lower(name)', unique: true
  end
end
