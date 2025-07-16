# frozen_string_literal: true

class CreatePrivateMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :private_messages do |t|
      t.string :message_text, null: false
      t.references :user_send, null: false
      t.references :user_received, null: false

      t.timestamps
    end
    add_foreign_key :private_messages, :users, column: :user_send_id
    add_foreign_key :private_messages, :users, column: :user_received_id
  end
end
