# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Channels' do
  describe 'non registered user management' do
    it 'cannot GET index' do
      get channels_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET new and redirects to the sign_in page' do
      get new_channel_path
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET edit and redirects to the sign_in page' do
      channel = create(:channel)
      get edit_channel_path(channel)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot GET show' do
      channel = create(:channel)
      get channel_path(channel)
      expect(response).to redirect_to(new_user_session_path)
      expect(flash[:alert]).to include I18n.t('devise.failure.unauthenticated')
    end

    it 'cannot DELETE destroy' do
      channel = create(:channel)
      delete channel_path(channel)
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
      get channels_path
      expect(response).to be_successful
    end

    it 'can GET show on which he subscribed' do
      channel = create(:channel)
      create(:channel_user, channel_id: channel.id, user_id: test_user.id)
      get channel_path(channel)
      expect(response).to be_successful
    end

    it 'cannot GET show channel on which he is not subscribed' do
      channel = create(:channel)
      get channel_path(channel)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can GET new' do
      get new_channel_path
      expect(response).to be_successful
    end

    it 'can POST create' do
      post channels_path, params: { channel: attributes_for(:channel) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.channel'))
    end

    it 'can GET edit his channel' do
      channel = create(:channel)
      create(:channel_user, channel_id: channel.id, user_id: test_user.id, user_role_in_channel: 'channel_admin')
      get edit_channel_path(channel)
      expect(response).to be_successful
    end

    it 'cannot GET edit alien channel' do
      channel = create(:channel)
      get edit_channel_path(channel)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'can PUT update' do
      channel = create(:channel, name: 'Sport')
      create(:channel_user, channel_id: channel.id, user_id: test_user.id, user_role_in_channel: 'channel_admin')
      put channel_path(channel), params: { channel: { name: 'Flowers' } }
      expect(channel.reload.name).to eq('Flowers')
      expect(response).to redirect_to(channel_url(channel))
      expect(flash[:notice]).to include(I18n.t('notice.update.channel'))
    end

    it 'can DELETE destroy his channel' do
      channel = create(:channel)
      create(:channel_user, channel_id: channel.id, user_id: test_user.id, user_role_in_channel: 'channel_admin')
      delete channel_path(channel)
      expect(response).to redirect_to(channels_url)
      expect(flash[:notice]).to include(I18n.t('notice.destroy.channel'))
    end

    it 'cannot DELETE destroy alien channel' do
      channel = create(:channel)
      delete channel_path(channel)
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
      get channels_path
      expect(response).to be_successful
    end

    it 'can GET show any channel' do
      channel = create(:channel)
      get channel_path(channel)
      expect(response).to be_successful
    end

    it 'can GET new' do
      get new_channel_path
      expect(response).to be_successful
    end

    it 'can POST create' do
      post channels_path, params: { channel: attributes_for(:channel) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.channel'))
    end

    it 'can GET edit any channel' do
      channel = create(:channel)
      get edit_channel_path(channel)
      expect(response).to be_successful
    end

    it 'can PUT update any channel' do
      channel = create(:channel, name: 'My_cats')
      put channel_path(channel), params: { channel: { name: 'My_dogs' } }
      expect(channel.reload.name).to eq('My_dogs')
      expect(response).to redirect_to(channel_url(channel))
      expect(flash[:notice]).to include(I18n.t('notice.update.channel'))
    end

    it 'can DELETE destroy any channel' do
      channel = create(:channel)
      delete channel_path(channel)
      expect(response).to redirect_to(channels_url)
      expect(flash[:notice]).to include(I18n.t('notice.destroy.channel'))
    end
  end
end
