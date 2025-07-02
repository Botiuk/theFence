# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ChatInvite do
  describe 'validations' do
    it 'is valid with valid attributes' do
      chat_invite = build(:chat_invite)
      expect(chat_invite).to be_valid
    end

    it 'is not valid without a chat_id' do
      chat_invite = build(:chat_invite, chat_id: nil)
      expect(chat_invite).not_to be_valid
    end

    it 'is not valid without a invite_key' do
      chat_invite = build(:chat_invite, invite_key: nil)
      expect(chat_invite).not_to be_valid
    end
  end
end
