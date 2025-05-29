# frozen_string_literal: true

FactoryBot.define do
  factory :channel do
    name { Faker::Movie.title }
    description { Faker::Movie.quote }
    channel_type { Channel.channel_types.keys.sample }
    invite_type { Channel.invite_types.keys.sample }
    message_type { Channel.message_types.keys.sample }
    channel_status { Channel.channel_statuses.keys.sample }
  end
end
