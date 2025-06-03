# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'ChannelUsers' do
  describe 'registered user management' do
    let(:test_user) { create(:user) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can POST create' do
      channel = create(:channel)
      post channel_users_path,
           params: { channel_user: attributes_for(:channel_user, channel_id: channel.id, user_id: test_user.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(flash[:notice]).to include(I18n.t('notice.create.channel_user'))
    end

    it 'can PUT update' do
      channel = create(:channel)
      create(:channel_user, channel_id: channel.id, user_id: test_user.id, user_role_in_channel: 'channel_admin')
      channel_user = create(:channel_user, channel_id: channel.id, user_role_in_channel: 'channel_user')
      put channel_user_path(channel_user), params: { channel_user: { user_role_in_channel: 'channel_moderator' } }
      expect(channel_user.reload.user_role_in_channel).to eq('channel_moderator')
      expect(response).to redirect_to(channel_user_path(id: channel_user.channel_id))
      expect(flash[:notice]).to include(I18n.t('notice.update.channel_user'))
    end

    it 'can DELETE destroy' do
      channel = create(:channel)
      channel_user = create(:channel_user, channel_id: channel.id, user_id: test_user.id)
      delete channel_user_path(channel_user)
      expect(response).to redirect_to(channels_path)
      expect(flash[:notice]).to include(I18n.t('notice.destroy.channel_user'))
    end
  end
end
