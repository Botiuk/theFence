# frozen_string_literal: true

FactoryBot.define do
  factory :deleted_chat do
    chat { FactoryBot.create(:chat) }
  end
end
