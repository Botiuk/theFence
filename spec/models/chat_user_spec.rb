# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ChatUser do
  describe 'validations' do
    it 'is valid with valid attributes' do
      chat_user = build(:chat_user)
      expect(chat_user).to be_valid
    end

    it 'is not valid without a user_id' do
      chat_user = build(:chat_user, user_id: nil)
      expect(chat_user).not_to be_valid
    end

    it 'is not valid without a chat_id' do
      chat_user = build(:chat_user, chat_id: nil)
      expect(chat_user).not_to be_valid
    end

    it 'is valid without a invite_key' do
      chat_user = build(:chat_user, invite_key: nil)
      expect(chat_user).to be_valid
    end

    it 'is not valid with not unique pair user_id-chat_id' do
      chat_user_one = create(:chat_user)
      chat_user_two = build(:chat_user, chat_id: chat_user_one.chat_id,
                                        user_id: chat_user_one.user_id)
      expect(chat_user_two).not_to be_valid
    end
  end

  describe 'user_role_in_chat when' do
    it 'role does not set in factory' do
      chat_user = build(:chat_user)
      expect(chat_user.user_role_in_chat).to eq('chat_user')
    end

    it 'role put on create' do
      chat_user = build(:chat_user, user_role_in_chat: 'chat_moderator')
      expect(chat_user.user_role_in_chat).to eq('chat_moderator')
    end

    it 'role put on change' do
      chat_user = create(:chat_user, user_role_in_chat: 'chat_user')
      chat_user.user_role_in_chat = 'chat_admin'
      chat_user.save
      expect(chat_user.user_role_in_chat).to eq('chat_admin')
    end
  end
end
