# frozen_string_literal: true

class CreateChannels < ActiveRecord::Migration[8.0]
  def change
    create_table :channels do |t|
      t.string :name, null: false
      t.text :description
      t.integer :channel_type, null: false, default: 0
      t.integer :invite_type, null: false, default: 0
      t.integer :message_type, null: false, default: 0
      t.integer :channel_status, null: false, default: 0

      t.timestamps
    end
    add_index :channels, 'lower(name)', unique: true
  end
end
