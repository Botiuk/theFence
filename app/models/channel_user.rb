# frozen_string_literal: true

class ChannelUser < ApplicationRecord
  belongs_to :channel
  belongs_to :user

  enum :user_role_in_channel, { channel_user: 0, channel_admin: 1, channel_moderator: 2 }, default: :channel_user

  validates :user_id, uniqueness: { scope: :channel_id }
end
