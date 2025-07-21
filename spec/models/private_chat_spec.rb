# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PrivateChat do
  describe 'validations' do
    it 'is valid with valid attributes' do
      private_chat = build(:private_chat)
      expect(private_chat).to be_valid
    end

    it 'is not valid without a user_send_id' do
      private_chat = build(:private_chat, user_send_id: nil)
      expect(private_chat).not_to be_valid
    end

    it 'is not valid without a user_received_id' do
      private_chat = build(:private_chat, user_received_id: nil)
      expect(private_chat).not_to be_valid
    end

    it 'is not valid with same users' do
      private_chat_one = create(:private_chat)
      private_chat_two = build(:private_chat, user_send_id: private_chat_one.user_send_id,
                                              user_received_id: private_chat_one.user_received_id)
      expect(private_chat_two).not_to be_valid
    end

    it 'is not valid with same users with different chat creation role' do
      private_chat_one = create(:private_chat)
      private_chat_two = build(:private_chat, user_send_id: private_chat_one.user_received_id,
                                              user_received_id: private_chat_one.user_send_id)
      expect(private_chat_two).not_to be_valid
    end
  end

  describe 'user_status' do
    it 'send_user_status does not set in factory' do
      private_chat = build(:private_chat)
      expect(private_chat.send_user_status).to eq('create_private_chat')
    end

    it 'received_user_status does not set in factory' do
      private_chat = build(:private_chat)
      expect(private_chat.received_user_status).to eq('invite_private_chat')
    end
  end
end
