# frozen_string_literal: true

class CreatePrivateChatMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :private_chat_messages do |t|
      t.references :private_chat, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :message_text, null: false

      t.timestamps
    end
  end
end
