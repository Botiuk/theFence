# frozen_string_literal: true

FactoryBot.define do
  factory :message do
    chat { FactoryBot.create(:chat) }
    user { FactoryBot.create(:user) }
    message_text { Faker::Movie.quote }
  end
end
