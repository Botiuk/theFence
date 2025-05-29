# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Channel do
  describe 'validations' do
    it 'is valid with valid attributes' do
      channel = build(:channel)
      expect(channel).to be_valid
    end

    it 'is not valid without a name' do
      channel = build(:channel, name: nil)
      expect(channel).not_to be_valid
    end

    it 'is not valid with not unique name, case sensetive false' do
      channel_one = create(:channel)
      channel_two = build(:channel, name: channel_one.name.swapcase)
      expect(channel_two).not_to be_valid
    end

    it 'is valid without a description' do
      channel = build(:channel, description: nil)
      expect(channel).to be_valid
    end
  end
end
