# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'ChatUsers' do
  describe 'registered user management' do
    let(:test_user) { create(:user) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can POST create' do
      chat = create(:chat)
      post chat_users_path,
           params: { chat_user: attributes_for(:chat_user, chat_id: chat.id, user_id: test_user.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.chat_user'))
    end

    it 'can PUT update' do
      chat = create(:chat)
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      chat_user = create(:chat_user, chat_id: chat.id, user_role_in_chat: 'chat_user')
      put chat_user_path(chat_user), params: { chat_user: { user_role_in_chat: 'chat_moderator' } }
      expect(chat_user.reload.user_role_in_chat).to eq('chat_moderator')
      expect(response).to redirect_to(chat_user_path(id: chat_user.chat_id))
      expect(flash[:notice]).to include(I18n.t('notice.update.chat_user'))
    end

    it 'can DELETE destroy' do
      chat = create(:chat)
      chat_user = create(:chat_user, chat_id: chat.id, user_id: test_user.id)
      delete chat_user_path(chat_user)
      expect(response).to redirect_to(chats_path)
      expect(flash[:notice]).to include(I18n.t('notice.destroy.chat_user'))
    end
  end
end
