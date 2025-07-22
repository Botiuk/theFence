# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PrivateChatMessage do
  describe 'validations' do
    it 'is valid with valid attributes' do
      private_chat_message = build(:private_chat_message)
      expect(private_chat_message).to be_valid
    end

    it 'is not valid without a user_id' do
      private_chat_message = build(:private_chat_message, user_id: nil)
      expect(private_chat_message).not_to be_valid
    end

    it 'is not valid without a private_chat_id' do
      private_chat_message = build(:private_chat_message, private_chat_id: nil)
      expect(private_chat_message).not_to be_valid
    end

    it 'is not valid without a message_text' do
      private_chat_message = build(:private_chat_message, message_text: nil)
      expect(private_chat_message).not_to be_valid
    end

    it 'is not valid if user not participant in private_chat' do
      private_chat = create(:private_chat)
      user = create(:user)
      private_chat_message = build(:private_chat_message, private_chat_id: private_chat.id, user_id: user.id)
      expect(private_chat_message).not_to be_valid
    end
  end
end
