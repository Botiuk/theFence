# frozen_string_literal: true

class Chanel < ApplicationRecord
  has_many :chanel_users, dependent: :destroy

  enum :chanel_type, { public_chanel: 0, private_chanel: 1 }, default: :public_chanel
  enum :invite_type, { free: 0, with_invite: 1 }, default: :free
  enum :message_type, { with_author: 0, anonimus: 1 }, default: :with_author
  enum :chanel_status, { active: 0, banned: 1 }, default: :active

  validates :name, presence: true, uniqueness: { case_sensitive: false }
end
