# frozen_string_literal: true

FactoryBot.define do
  factory :private_chat_message do
    private_chat { FactoryBot.create(:private_chat) }
    user { private_chat.user_send }
    message_text { Faker::Movies::HarryPotter.quote }
  end
end
