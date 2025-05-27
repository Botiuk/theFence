# frozen_string_literal: true

FactoryBot.define do
  factory :chanel_user do
    chanel { FactoryBot.create(:chanel) }
    user { FactoryBot.create(:user) }
  end
end
