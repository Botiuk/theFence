# frozen_string_literal: true

class CreateChanelUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :chanel_users do |t|
      t.references :chanel, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.integer :user_role_in_chanel, null: false, default: 0

      t.timestamps
    end
    add_index :chanel_users, %i[user_id chanel_id], unique: true
  end
end
