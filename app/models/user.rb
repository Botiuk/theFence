# frozen_string_literal: true

class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  has_many :channel_users, dependent: :destroy
  has_many :messages, dependent: :destroy

  enum :role, { user: 0, admin: 1 }, default: :user
end
