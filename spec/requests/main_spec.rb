# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Main' do
  describe 'non registered user management' do
    it 'can GET index' do
      get root_path
      expect(response).to be_successful
    end
  end

  describe 'registered user management (not dependent on role)' do
    let(:test_user) { create(:user, role: %w[user admin].sample) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can GET index' do
      get root_path
      expect(response).to be_successful
    end
  end
end
