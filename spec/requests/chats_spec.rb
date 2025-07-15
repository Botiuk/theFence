# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Chats' do
  describe 'non registered user management' do
    it 'cannot GET index' do
      get chats_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET new and redirects to the sign_in page' do
      get new_chat_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET edit and redirects to the sign_in page' do
      chat = create(:chat)
      get edit_chat_path(chat)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET show' do
      chat = create(:chat)
      get chat_path(chat)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot DELETE destroy' do
      chat = create(:chat)
      delete chat_path(chat)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET chat_users' do
      chat = create(:chat)
      get chat_users_path(id: chat.id)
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
      get chats_path
      expect(response).to be_successful
    end

    it 'can GET show on which he subscribed' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id)
      get chat_path(chat)
      expect(response).to be_successful
    end

    it 'cannot GET show on which he subscribed if chat banned' do
      chat = create(:chat, chat_status: 'banned')
      create(:chat_user, chat_id: chat.id, user_id: test_user.id)
      get chat_path(chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET show on which he subscribed if he is banned' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id)
      create(:chat_banned_user, chat_id: chat.id, banned_user_id: test_user.id)
      get chat_path(chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET show chat on which he is not subscribed' do
      chat = create(:chat)
      get chat_path(chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can GET new' do
      get new_chat_path
      expect(response).to be_successful
    end

    it 'can POST create' do
      post chats_path, params: { chat: attributes_for(:chat) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.chat'))
    end

    it 'can GET edit his chat' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      get edit_chat_path(chat)
      expect(response).to be_successful
    end

    it 'cannot GET edit his chat if chat banned' do
      chat = create(:chat, chat_status: 'banned')
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      get edit_chat_path(chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET edit alien chat' do
      chat = create(:chat)
      get edit_chat_path(chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can PUT update' do
      chat = create(:chat, name: 'Sport')
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      put chat_path(chat), params: { chat: { name: 'Flowers' } }
      expect(chat.reload.name).to eq('Flowers')
      expect(response).to redirect_to(chat_url(chat))
      expect(flash[:notice]).to include(I18n.t('notice.update.chat'))
    end

    it 'can DELETE destroy his chat' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      delete chat_path(chat)
      expect(response).to redirect_to(chats_url)
      expect(flash[:notice]).to include(I18n.t('notice.destroy.chat'))
    end

    it 'cannot DELETE destroy his chat if chat banned' do
      chat = create(:chat, chat_status: 'banned')
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      delete chat_path(chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot DELETE destroy alien chat' do
      chat = create(:chat)
      delete chat_path(chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can GET chat_users, if he is chat_admin' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      get chat_users_path(id: chat.id)
      expect(response).to be_successful
    end

    it 'cannot GET chat_users, if he is chat_admin and chat banned' do
      chat = create(:chat, chat_status: 'banned')
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      get chat_users_path(id: chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET chat_users, if he is not chat_admin' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id)
      get chat_users_path(id: chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET chat_users if he is not subscribed to chat' do
      chat = create(:chat)
      get chat_users_path(id: chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end

  describe 'user-admin management' do
    let(:test_user) { create(:user, role: 'admin') }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can GET index' do
      get chats_path
      expect(response).to be_successful
    end

    it 'can GET show any chat' do
      chat = create(:chat)
      get chat_path(chat)
      expect(response).to be_successful
    end

    it 'can GET edit any chat' do
      chat = create(:chat)
      get edit_chat_path(chat)
      expect(response).to be_successful
    end

    it 'can PUT update any chat' do
      chat = create(:chat, name: 'My_cats')
      put chat_path(chat), params: { chat: { name: 'My_dogs' } }
      expect(chat.reload.name).to eq('My_dogs')
      expect(response).to redirect_to(chat_url(chat))
      expect(flash[:notice]).to include(I18n.t('notice.update.chat'))
    end

    it 'cannot DELETE destroy any chat' do
      chat = create(:chat)
      delete chat_path(chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET chat_users' do
      chat = create(:chat)
      get chat_users_path(id: chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end
end
