# frozen_string_literal: true

FactoryBot.define do
  factory :chat_user do
    chat { FactoryBot.create(:chat) }
    user { FactoryBot.create(:user) }
  end
end
