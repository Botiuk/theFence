# frozen_string_literal: true

class CreateChannelUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :channel_users do |t|
      t.references :channel, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :user_role_in_channel, null: false, default: 0

      t.timestamps
    end
    add_index :channel_users, %i[user_id channel_id], unique: true
  end
end
