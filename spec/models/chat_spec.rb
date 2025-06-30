# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Chat do
  describe 'validations' do
    it 'is valid with valid attributes' do
      chat = build(:chat)
      expect(chat).to be_valid
    end

    it 'is not valid without a name' do
      chat = build(:chat, name: nil)
      expect(chat).not_to be_valid
    end

    it 'is not valid with not unique name, case sensetive false' do
      chat_one = create(:chat)
      chat_two = build(:chat, name: chat_one.name.swapcase)
      expect(chat_two).not_to be_valid
    end

    it 'is valid without a description' do
      chat = build(:chat, description: nil)
      expect(chat).to be_valid
    end

    it 'is not valid when private_chat with piblic invite' do
      chat = build(:chat, chat_type: 'private_chat', invite_type: 'free')
      expect(chat).not_to be_valid
    end
  end
end
