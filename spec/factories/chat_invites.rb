# frozen_string_literal: true

FactoryBot.define do
  factory :chat_invite do
    chat { FactoryBot.create(:chat) }
    invite_key { Faker::Alphanumeric.unique.alphanumeric(number: 10) }
  end
end
