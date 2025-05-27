# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ChanelUser do
  describe 'validations' do
    it 'is valid with valid attributes' do
      chanel_user = build(:chanel_user)
      expect(chanel_user).to be_valid
    end

    it 'is not valid without a user_id' do
      chanel_user = build(:chanel_user, user_id: nil)
      expect(chanel_user).not_to be_valid
    end

    it 'is not valid without a chane_id' do
      chanel_user = build(:chanel_user, chanel_id: nil)
      expect(chanel_user).not_to be_valid
    end

    it 'is not valid with not unique pair user_id-chanel_id' do
      chanel_user_one = create(:chanel_user)
      chanel_user_two = build(:chanel_user, chanel_id: chanel_user_one.chanel_id, user_id: chanel_user_one.user_id)
      expect(chanel_user_two).not_to be_valid
    end
  end

  describe 'user_role_in_chanel when' do
    it 'role does not set in factory' do
      chanel_user = build(:chanel_user)
      expect(chanel_user.user_role_in_chanel).to eq('chanel_user')
    end

    it 'role put on create' do
      chanel_user = build(:chanel_user, user_role_in_chanel: 'chanel_moderator')
      expect(chanel_user.user_role_in_chanel).to eq('chanel_moderator')
    end

    it 'role put on change' do
      chanel_user = create(:chanel_user, user_role_in_chanel: 'chanel_user')
      chanel_user.user_role_in_chanel = 'chanel_admin'
      chanel_user.save
      expect(chanel_user.user_role_in_chanel).to eq('chanel_admin')
    end
  end
end
