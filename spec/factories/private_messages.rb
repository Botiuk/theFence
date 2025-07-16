# frozen_string_literal: true

FactoryBot.define do
  factory :private_message do
    message_text { Faker::Movie.quote }
    user_send { FactoryBot.create(:user) }
    user_received { FactoryBot.create(:user) }
  end
end
