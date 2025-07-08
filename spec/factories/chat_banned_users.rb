# frozen_string_literal: true

FactoryBot.define do
  factory :chat_banned_user do
    chat { FactoryBot.create(:chat) }
    banned_user { FactoryBot.create(:user) }
    who_banned { FactoryBot.create(:user) }
    why_banned { Faker::Quote.yoda }
  end
end
