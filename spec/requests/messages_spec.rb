# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Messages' do
  describe 'user subscribed to chat' do
    let(:test_user) { create(:user) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can GET show' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: 'chat_user')
      message = create(:message, chat_id: chat.id)
      create(:chat_user, chat_id: message.chat_id, user_id: message.user_id)
      get message_path(message)
      expect(response).to be_successful
    end

    it 'can POST create' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: 'chat_user')
      post messages_path,
           params: { message: attributes_for(:message, chat_id: chat.id, user_id: test_user.id) }
      expect(response).to redirect_to(chat_path(chat))
    end

    it 'cannot DELETE destroy' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: 'chat_user')
      message = create(:message, chat_id: chat.id, user_id: test_user.id)
      delete message_path(message)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end

  describe 'user admin or moderator of chat' do
    let(:test_user) { create(:user) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can GET show' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      message = create(:message, chat_id: chat.id)
      create(:chat_user, chat_id: message.chat_id, user_id: message.user_id)
      get message_path(message)
      expect(response).to be_successful
    end

    it 'can POST create' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      post messages_path,
           params: { message: attributes_for(:message, chat_id: chat.id, user_id: test_user.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(response.body).to include(chat.name)
    end

    it 'can DELETE destroy' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      message = create(:message, chat_id: chat.id)
      delete message_path(message)
      expect(response).to redirect_to(chat_path(chat))
      expect(flash[:notice]).to include(I18n.t('notice.destroy.message'))
    end
  end
end
