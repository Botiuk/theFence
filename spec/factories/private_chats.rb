# frozen_string_literal: true

FactoryBot.define do
  factory :private_chat do
    user_send { FactoryBot.create(:user) }
    user_received { FactoryBot.create(:user) }
  end
end
