# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'ChatBannedUsers' do
  describe 'not registered user management' do
    let(:chat) { create(:chat) }

    it 'cannot GET index' do
      get chat_banned_users_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET new and redirects to the sign_in page' do
      get new_chat_banned_user_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'can DELETE destroy' do
      chat_user = create(:chat_user, chat_id: chat.id)
      chat_banned_user = create(:chat_banned_user, chat_id: chat.id, banned_user_id: chat_user.user_id)
      delete chat_banned_user_path(chat_banned_user)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end
  end

  describe 'registered user management' do
    let(:test_user) { create(:user) }
    let(:chat) { create(:chat) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can GET index if chat admin or moderator and params chat_id present' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      get chat_banned_users_path(chat_id: chat.id)
      expect(response).to be_successful
    end

    it 'cannot GET index if chat admin or moderator without params chat_id' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      get chat_banned_users_path
      expect(response).to redirect_to(chats_path)
    end

    it 'cannot GET index if he is subscribed but not admin or moderator' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: 'chat_user')
      get chat_banned_users_path(chat_id: chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET index if he is not subscribed' do
      get chat_banned_users_path(chat_id: chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can GET new if chat admin or moderator and params chat_id and banned_user_id present' do
      user = create(:user)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      get new_chat_banned_user_path(chat_id: chat.id, banned_user_id: user.id)
      expect(response).to be_successful
    end

    it 'cannot GET new if chat admin or moderator and params chat_id empty, banned_user_id present' do
      user = create(:user)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      get new_chat_banned_user_path(banned_user_id: user.id)
      expect(response).to redirect_to(chats_path)
    end

    it 'cannot GET new if chat admin or moderator and params chat_id present, banned_user_id empty' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      get new_chat_banned_user_path(chat_id: chat.id)
      expect(response).to redirect_to(chats_path)
    end

    it 'can POST create if chat admin or moderator' do
      user = create(:user)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      post chat_banned_users_path,
           params: { chat_banned_user: attributes_for(:chat_banned_user, chat_id: chat.id, banned_user_id: user.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.chat_banned_user'))
    end

    it 'can DELETE destroy if chat admin or moderator' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      user = create(:user)
      create(:chat_user, chat_id: chat.id, user_id: user.id,
                         user_role_in_chat: 'chat_user')
      chat_banned_user = create(:chat_banned_user, chat_id: chat.id, banned_user_id: user.id)
      delete chat_banned_user_path(chat_banned_user)
      expect(response).to redirect_to(chat_path(chat))
      expect(flash[:notice]).to include(I18n.t('notice.destroy.chat_banned_user'))
    end

    it 'cannot DELETE destroy if chat user' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: 'chat_user')
      user = create(:user)
      create(:chat_user, chat_id: chat.id, user_id: user.id,
                         user_role_in_chat: 'chat_user')
      chat_banned_user = create(:chat_banned_user, chat_id: chat.id, banned_user_id: user.id)
      delete chat_banned_user_path(chat_banned_user)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end
end
