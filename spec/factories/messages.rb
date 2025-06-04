# frozen_string_literal: true

FactoryBot.define do
  factory :message do
    channel { FactoryBot.create(:channel) }
    user { FactoryBot.create(:user) }
    message_text { Faker::Movie.quote }
  end
end
