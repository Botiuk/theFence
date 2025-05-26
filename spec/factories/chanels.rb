# frozen_string_literal: true

FactoryBot.define do
  factory :chanel do
    name { Faker::Movie.title }
    description { Faker::Movie.quote }
    chanel_type { Chanel.chanel_types.keys.sample }
    invite_type { Chanel.invite_types.keys.sample }
    message_type { Chanel.message_types.keys.sample }
    chanel_status { Chanel.chanel_statuses.keys.sample }
  end
end
