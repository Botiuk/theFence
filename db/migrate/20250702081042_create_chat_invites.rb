# frozen_string_literal: true

class CreateChatInvites < ActiveRecord::Migration[8.0]
  def change
    create_table :chat_invites do |t|
      t.references :chat, null: false, foreign_key: true
      t.string :invite_key, null: false

      t.timestamps
    end
  end
end
