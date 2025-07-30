# frozen_string_literal: true

class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  has_many :chat_users, dependent: :destroy
  has_many :messages, dependent: :destroy
  has_many :banned_user_chat_banned_users, class_name: 'ChatBannedUser', foreign_key: 'banned_user_id',
                                           dependent: :destroy, inverse_of: :user
  has_many :who_banned_chat_banned_users, class_name: 'ChatBannedUser', foreign_key: 'who_banned_id',
                                          dependent: :destroy, inverse_of: :user
  has_many :user_send_private_messages, class_name: 'PrivateChat', foreign_key: 'user_send_id',
                                        dependent: :destroy, inverse_of: :user
  has_many :user_received_private_messages, class_name: 'PrivateChat', foreign_key: 'user_received_id',
                                            dependent: :destroy, inverse_of: :user
  has_many :private_chat_messages, dependent: :destroy

  enum :role, { user: 0, admin: 1 }, default: :user

  def self.ransackable_attributes(_auth_object = nil)
    %w[email role]
  end

  def self.ransackable_associations(_auth_object = nil)
    %w[banned_user_chat_banned_users chat_users messages private_chat_messages
       user_received_private_messages user_send_private_messages who_banned_chat_banned_users]
  end
end
