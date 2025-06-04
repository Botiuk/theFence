# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Message do
  describe 'validations' do
    it 'is valid with valid attributes' do
      message = build(:message)
      expect(message).to be_valid
    end

    it 'is not valid without a user_id' do
      message = build(:message, user_id: nil)
      expect(message).not_to be_valid
    end

    it 'is not valid without a channel_id' do
      message = build(:message, channel_id: nil)
      expect(message).not_to be_valid
    end

    it 'is not valid without a message_text' do
      message = build(:message, message_text: nil)
      expect(message).not_to be_valid
    end
  end
end
