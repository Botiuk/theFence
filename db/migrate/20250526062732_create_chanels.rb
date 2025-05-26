# frozen_string_literal: true

class CreateChanels < ActiveRecord::Migration[8.0]
  def change
    create_table :chanels do |t|
      t.string :name, null: false
      t.text :description
      t.integer :chanel_type, null: false, default: 0
      t.integer :invite_type, null: false, default: 0
      t.integer :message_type, null: false, default: 0
      t.integer :chanel_status, null: false, default: 0

      t.timestamps
    end
    add_index :chanels, 'lower(name)', unique: true
  end
end
