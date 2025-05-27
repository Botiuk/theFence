# frozen_string_literal: true

class ChanelUser < ApplicationRecord
  belongs_to :chanel
  belongs_to :user

  enum :user_role_in_chanel, { chanel_user: 0, chanel_admin: 1, chanel_moderator: 2 }, default: :chanel_user

  validates :user_id, uniqueness: { scope: :chanel_id }
end
