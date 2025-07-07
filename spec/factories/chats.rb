# frozen_string_literal: true

FactoryBot.define do
  factory :chat do
    name { Faker::Movie.title }
    description { Faker::Movie.quote }
    chat_type { 'public_chat' }
    invite_type { 'free' }
    message_type { Chat.message_types.keys.sample }
    chat_status { 'active' }
  end
end
