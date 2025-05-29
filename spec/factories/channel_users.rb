# frozen_string_literal: true

FactoryBot.define do
  factory :channel_user do
    channel { FactoryBot.create(:channel) }
    user { FactoryBot.create(:user) }
  end
end
