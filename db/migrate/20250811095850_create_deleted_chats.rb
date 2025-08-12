# frozen_string_literal: true

class CreateDeletedChats < ActiveRecord::Migration[8.0]
  def change
    create_table :deleted_chats do |t|
      t.references :chat, null: false, index: { unique: true }, foreign_key: true

      t.timestamps
    end
  end
end
