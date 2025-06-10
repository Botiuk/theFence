# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Messages' do
  describe 'user not subscribed to channel' do
    let(:test_user) { create(:user) }
    let(:channel) { create(:channel) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'cannot POST create' do
      post messages_path,
           params: { message: attributes_for(:message, channel_id: channel.id, user_id: test_user.id) }
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end

    it 'cannot DELETE destroy' do
      message = create(:message, channel_id: channel.id)
      delete message_path(message)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end

  describe 'user subscribed to channel' do
    let(:test_user) { create(:user) }
    let(:channel) { create(:channel) }
    let(:channel_user) do
      create(:channel_user, channel_id: channel.id, user_id: test_user.id, user_role_in_channel: 'channel_user')
    end

    before do
      login_as(test_user, scope: :user)
    end

    it 'can POST create' do
      post messages_path,
           params: { message: attributes_for(:message, channel_id: channel.id, user_id: test_user.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(response.body).to include(channel.name)
    end

    it 'cannot DELETE destroy' do
      message = create(:message, channel_id: channel.id, user_id: test_user.id)
      delete message_path(message)
      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to include I18n.t('alert.cancan_access_denied')
    end
  end

  describe 'user admin or moderator of channel' do
    let(:test_user) { create(:user) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can POST create' do
      channel = create(:channel)
      create(:channel_user, channel_id: channel.id, user_id: test_user.id,
                            user_role_in_channel: %w[channel_admin channel_moderator].sample)
      post messages_path,
           params: { message: attributes_for(:message, channel_id: channel.id, user_id: test_user.id) }
      expect(response).to be_redirect
      follow_redirect!
      expect(response.body).to include(channel.name)
    end

    it 'can DELETE destroy' do
      channel = create(:channel)
      create(:channel_user, channel_id: channel.id, user_id: test_user.id,
                            user_role_in_channel: %w[channel_admin channel_moderator].sample)
      message = create(:message, channel_id: channel.id)
      delete message_path(message)
      expect(response).to redirect_to(channel_path(channel))
      expect(flash[:notice]).to include(I18n.t('notice.destroy.message'))
    end
  end
end
