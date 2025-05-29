# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ChannelUser do
  describe 'validations' do
    it 'is valid with valid attributes' do
      channel_user = build(:channel_user)
      expect(channel_user).to be_valid
    end

    it 'is not valid without a user_id' do
      channel_user = build(:channel_user, user_id: nil)
      expect(channel_user).not_to be_valid
    end

    it 'is not valid without a channel_id' do
      channel_user = build(:channel_user, channel_id: nil)
      expect(channel_user).not_to be_valid
    end

    it 'is not valid with not unique pair user_id-channel_id' do
      channel_user_one = create(:channel_user)
      channel_user_two = build(:channel_user, channel_id: channel_user_one.channel_id,
                                              user_id: channel_user_one.user_id)
      expect(channel_user_two).not_to be_valid
    end
  end

  describe 'user_role_in_channel when' do
    it 'role does not set in factory' do
      channel_user = build(:channel_user)
      expect(channel_user.user_role_in_channel).to eq('channel_user')
    end

    it 'role put on create' do
      channel_user = build(:channel_user, user_role_in_channel: 'channel_moderator')
      expect(channel_user.user_role_in_channel).to eq('channel_moderator')
    end

    it 'role put on change' do
      channel_user = create(:channel_user, user_role_in_channel: 'channel_user')
      channel_user.user_role_in_channel = 'channel_admin'
      channel_user.save
      expect(channel_user.user_role_in_channel).to eq('channel_admin')
    end
  end
end
