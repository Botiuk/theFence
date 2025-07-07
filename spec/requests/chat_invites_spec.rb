# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'ChatInvites' do
  describe 'not registered user management' do
    it 'cannot PUT update' do
      chat_invite = create(:chat_invite, invite_key: '12345')
      put chat_invite_path(chat_invite), params: { chat_invite: { invite_key: 'abc' } }
      expect(chat_invite.reload.invite_key).to eq('12345')
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot DELETE destroy if he is not subscribed' do
      chat_invite = create(:chat_invite)
      delete chat_invite_path(chat_invite)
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

    it 'can POST create' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      post chat_invites_path,
           params: { chat_invite: attributes_for(:chat_invite, chat_id: chat.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.chat_invite'))
    end

    it 'can PUT update' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      chat_invite = create(:chat_invite, chat_id: chat.id, invite_key: '12345')
      put chat_invite_path(chat_invite), params: { chat_invite: { invite_key: 'abc' } }
      expect(chat_invite.reload.invite_key).to eq('abc')
      expect(response).to redirect_to(chat_path(chat))
      expect(flash[:notice]).to include(I18n.t('notice.update.chat_invite'))
    end

    it 'cannot PUT update if he is not chat admin' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_user chat_moderator].sample)
      chat_invite = create(:chat_invite, chat_id: chat.id, invite_key: '12345')
      put chat_invite_path(chat_invite), params: { chat_invite: { invite_key: 'abc' } }
      expect(chat_invite.reload.invite_key).to eq('12345')
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot PUT update if he is not subscribed' do
      chat_invite = create(:chat_invite, chat_id: chat.id, invite_key: '12345')
      put chat_invite_path(chat_invite), params: { chat_invite: { invite_key: 'abc' } }
      expect(chat_invite.reload.invite_key).to eq('12345')
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can DELETE destroy' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      chat_invite = create(:chat_invite, chat_id: chat.id)
      delete chat_invite_path(chat_invite)
      expect(response).to redirect_to(chat_path(chat))
      expect(flash[:notice]).to include(I18n.t('notice.destroy.chat_invite'))
    end

    it 'cannot DELETE destroy if he is not chat admin' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id,
                         user_role_in_chat: %w[chat_user chat_moderator].sample)
      chat_invite = create(:chat_invite, chat_id: chat.id)
      delete chat_invite_path(chat_invite)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot DELETE destroy if he is not subscribed' do
      chat_invite = create(:chat_invite, chat_id: chat.id)
      delete chat_invite_path(chat_invite)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end
end
