# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'PrivateChats' do
  describe 'non registered user management' do
    it 'cannot GET index' do
      get private_chats_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET show' do
      private_chat = create(:private_chat)
      get private_chat_path(private_chat)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot DELETE destroy' do
      private_chat = create(:private_chat)
      delete private_chat_path(private_chat)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET private_chat_archived_messages' do
      private_chat = create(:private_chat)
      get private_chat_archived_messages_path(id: private_chat.id)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end
  end

  describe 'registered user management' do
    let(:test_user) { create(:user) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can GET index' do
      get private_chats_path
      expect(response).to be_successful
    end

    it 'can GET show on which he is user_send' do
      private_chat = create(:private_chat, user_send_id: test_user.id)
      get private_chat_path(private_chat)
      expect(response).to be_successful
    end

    it 'can GET show on which he is user_received' do
      private_chat = create(:private_chat, user_received_id: test_user.id)
      get private_chat_path(private_chat)
      expect(response).to be_successful
    end

    it 'cannot GET show on which he is not user_send or user_received' do
      private_chat = create(:private_chat)
      get private_chat_path(private_chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can POST create' do
      other_user = create(:user)
      post private_chats_path, params: { private_chat: attributes_for(:private_chat, user_received_id: other_user.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.private_chat'))
    end

    it 'can PUT update on which he is user_send' do
      private_chat = create(:private_chat, user_send_id: test_user.id)
      expect(private_chat.received_user_status).to eq('invite_private_chat')
      put private_chat_path(private_chat), params: { private_chat: { received_user_status: 'send_block' } }
      expect(private_chat.reload.received_user_status).to eq('send_block')
      expect(response).to redirect_to(private_chat_url(private_chat))
      expect(flash[:notice]).to include(I18n.t('notice.update.private_chat'))
    end

    it 'can PUT update on which he is user_received' do
      private_chat = create(:private_chat, user_received_id: test_user.id)
      expect(private_chat.received_user_status).to eq('invite_private_chat')
      put private_chat_path(private_chat), params: { private_chat: { received_user_status: 'received_active' } }
      expect(private_chat.reload.received_user_status).to eq('received_active')
      expect(response).to redirect_to(private_chat_url(private_chat))
      expect(flash[:notice]).to include(I18n.t('notice.update.private_chat'))
    end

    it 'cannot PUT update on which he is not user_send or user_received' do
      private_chat = create(:private_chat)
      expect(private_chat.received_user_status).to eq('invite_private_chat')
      put private_chat_path(private_chat), params: { private_chat: { received_user_status: 'received_active' } }
      expect(private_chat.reload.received_user_status).to eq('invite_private_chat')
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can DELETE destroy private_chat in wich he is user_send and invite not acepted' do
      private_chat = create(:private_chat, user_send_id: test_user.id)
      delete private_chat_path(private_chat)
      expect(response).to redirect_to(private_chats_url)
      expect(flash[:notice]).to include(I18n.t('notice.destroy.private_chat'))
    end

    it 'cannot DELETE destroy private_chat in wich he is user_send and invite acepted' do
      private_chat = create(:private_chat, user_send_id: test_user.id,
                                           received_user_status: %w[received_active send_block].sample)
      delete private_chat_path(private_chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot DELETE destroy to private_chat in wich he is user_received and invite not acepted' do
      private_chat = create(:private_chat, user_received_id: test_user.id)
      delete private_chat_path(private_chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot DELETE destroy not his private_chat' do
      private_chat = create(:private_chat)
      delete private_chat_path(private_chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET private_chat_archived_messages if he not participant' do
      private_chat = create(:private_chat)
      get private_chat_archived_messages_path(id: private_chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can GET chat_archived_messages if he is user_send' do
      private_chat = create(:private_chat, user_send_id: test_user.id)
      get private_chat_archived_messages_path(id: private_chat.id)
      expect(response).to be_successful
    end

    it 'can GET chat_archived_messages if he is user_received' do
      private_chat = create(:private_chat, user_received_id: test_user.id)
      get private_chat_archived_messages_path(id: private_chat.id)
      expect(response).to be_successful
    end
  end
end
