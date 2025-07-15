# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'ChatUsers' do
  describe 'not registered user management' do
    let(:chat) { create(:chat) }

    it 'cannot GET index' do
      get chat_users_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot PUT update' do
      chat_user = create(:chat_user, chat_id: chat.id, user_role_in_chat: 'chat_user')
      put chat_user_path(chat_user), params: { chat_user: { user_role_in_chat: 'chat_moderator' } }
      expect(chat_user.reload.user_role_in_chat).to eq('chat_user')
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot DELETE destroy' do
      chat_user = create(:chat_user, chat_id: chat.id)
      delete chat_user_path(chat_user)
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
      get chat_users_path(chat_id: chat.id)
      expect(response).to be_successful
    end

    it 'cannot GET index if chat admin or moderator without params chat_id' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_admin chat_moderator].sample)
      get chat_users_path
      expect(response).to redirect_to(chats_path)
    end

    it 'cannot GET index if he is subscribed but not admin or moderator' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: 'chat_user')
      get chat_users_path(chat_id: chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot GET index if he is not subscribed' do
      get chat_users_path(chat_id: chat.id)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can GET new with params chat_id' do
      get new_chat_user_path(chat_id: chat.id)
      expect(response).to be_successful
    end

    it 'cannot GET new without params chat_id' do
      get new_chat_user_path
      expect(response).to redirect_to(chats_path)
    end

    it 'cannot GET new to chat which now subscribed' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id)
      get new_chat_user_path(chat_id: chat.id)
      expect(response).to redirect_to(chat_path(chat))
      expect(flash[:notice]).to include(I18n.t('notice.chat_user_exist'))
    end

    it 'cannot GET new to chat wich need invite without params invite_key' do
      chat = create(:chat, invite_type: 'with_invite')
      get new_chat_user_path(chat_id: chat.id)
      expect(response).to redirect_to(chats_path)
      expect(flash[:alert]).to include(I18n.t('alert.chat_user.need_invite'))
    end

    it 'cannot GET new to chat wich need invite with wrong invite_key' do
      chat = create(:chat, invite_type: 'with_invite')
      create(:chat_invite, chat_id: chat.id, invite_key: '12345')
      get new_chat_user_path(chat_id: chat.id, invite_key: 'abcd')
      expect(response).to redirect_to(chats_path)
      expect(flash[:alert]).to include(I18n.t('alert.chat_user.wrong_invite'))
    end

    it 'can GET new to chat wich need invite with true invite_key' do
      chat = create(:chat, invite_type: 'with_invite')
      chat_invite = create(:chat_invite, chat_id: chat.id)
      get new_chat_user_path(chat_id: chat.id, invite_key: chat_invite.invite_key)
      expect(response).to be_successful
    end

    it 'can POST create' do
      post chat_users_path,
           params: { chat_user: attributes_for(:chat_user, chat_id: chat.id, user_id: test_user.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.chat_user'))
    end

    it 'cannot POST create if chat need invite and params invite_key blank' do
      chat = create(:chat, invite_type: 'with_invite')
      post chat_users_path,
           params: { chat_user: attributes_for(:chat_user, chat_id: chat.id, user_id: test_user.id) }
      expect(response).to have_http_status(:no_content)
    end

    it 'cannot POST create if chat need invite and params invite_key not true' do
      chat = create(:chat, invite_type: 'with_invite')
      create(:chat_invite, chat_id: chat.id, invite_key: '123')
      post chat_users_path,
           params: { chat_user: attributes_for(:chat_user, chat_id: chat.id, user_id: test_user.id, invite_key: 'abc') }
      expect(response).to have_http_status(:no_content)
    end

    it 'can PUT update' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      chat_user = create(:chat_user, chat_id: chat.id, user_role_in_chat: 'chat_user')
      put chat_user_path(chat_user), params: { chat_user: { user_role_in_chat: 'chat_moderator' } }
      expect(chat_user.reload.user_role_in_chat).to eq('chat_moderator')
      expect(response).to redirect_to(chat_user_path(id: chat_user.chat_id))
      expect(flash[:notice]).to include(I18n.t('notice.update.chat_user'))
    end

    it 'cannot PUT update if he is not chat_admin' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_user chat_moderator].sample)
      chat_user = create(:chat_user, chat_id: chat.id, user_role_in_chat: 'chat_user')
      put chat_user_path(chat_user), params: { chat_user: { user_role_in_chat: 'chat_moderator' } }
      expect(chat_user.reload.user_role_in_chat).to eq('chat_user')
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot PUT update if he is not subscribed' do
      chat_user = create(:chat_user, chat_id: chat.id, user_role_in_chat: 'chat_user')
      put chat_user_path(chat_user), params: { chat_user: { user_role_in_chat: 'chat_moderator' } }
      expect(chat_user.reload.user_role_in_chat).to eq('chat_user')
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can DELETE destroy' do
      chat_user = create(:chat_user, chat_id: chat.id, user_id: test_user.id)
      delete chat_user_path(chat_user)
      expect(response).to redirect_to(chats_path)
      expect(flash[:notice]).to include(I18n.t('notice.destroy.chat_user'))
    end

    it 'cannot DELETE destroy other subscribed to this chat user' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_user chat_admin chat_moderator].sample)
      chat_user = create(:chat_user, chat_id: chat.id)
      delete chat_user_path(chat_user)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot DELETE destroy if not subscribed to chat' do
      chat_user = create(:chat_user)
      delete chat_user_path(chat_user)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end
end
