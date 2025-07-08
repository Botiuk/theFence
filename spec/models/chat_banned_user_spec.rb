# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ChatBannedUser do
  describe 'validations' do
    it 'is valid with valid attributes' do
      chat_banned_user = build(:chat_banned_user)
      expect(chat_banned_user).to be_valid
    end

    it 'is not valid without a chat_id' do
      chat_banned_user = build(:chat_banned_user, chat_id: nil)
      expect(chat_banned_user).not_to be_valid
    end

    it 'is not valid without a banned_user_id' do
      chat_banned_user = build(:chat_banned_user, banned_user_id: nil)
      expect(chat_banned_user).not_to be_valid
    end

    it 'is not valid without a who_banned_id' do
      chat_banned_user = build(:chat_banned_user, who_banned_id: nil)
      expect(chat_banned_user).not_to be_valid
    end

    it 'is not valid without a why_banned' do
      chat_banned_user = build(:chat_banned_user, why_banned: nil)
      expect(chat_banned_user).not_to be_valid
    end
  end
end
