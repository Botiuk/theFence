# frozen_string_literal: true

class Channel < ApplicationRecord
  has_many :channel_users, dependent: :destroy
  has_many :messages, dependent: :destroy

  enum :channel_type, { public_channel: 0, private_channel: 1 }, default: :public_channel
  enum :invite_type, { free: 0, with_invite: 1 }, default: :free
  enum :message_type, { with_author: 0, anonimus: 1 }, default: :with_author
  enum :channel_status, { active: 0, banned: 1 }, default: :active

  validates :name, presence: true, uniqueness: { case_sensitive: false }
end
