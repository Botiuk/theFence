# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'DeletedChats' do
  describe 'non registered user management' do
    it 'cannot DELETE destroy' do
      deleted_chat = create(:deleted_chat)
      delete deleted_chat_path(deleted_chat)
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

    it 'can POST create if he is chat_admin' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      post deleted_chats_path, params: { deleted_chat: attributes_for(:deleted_chat, chat_id: chat.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.deleted_chat'))
    end

    it 'can DELETE destroy his deleted_chat' do
      create(:chat_user, chat_id: chat.id, user_id: test_user.id, user_role_in_chat: 'chat_admin')
      deleted_chat = create(:deleted_chat, chat_id: chat.id)
      delete deleted_chat_path(deleted_chat)
      expect(response).to redirect_to(chat_path(chat))
      expect(flash[:notice]).to include(I18n.t('notice.destroy.deleted_chat'))
    end

    it 'cannot DELETE destroy alien deleted_chat' do
      deleted_chat = create(:deleted_chat)
      delete deleted_chat_path(deleted_chat)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end
end
