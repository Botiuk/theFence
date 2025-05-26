# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Chanel do
  describe 'validations' do
    it 'is valid with valid attributes' do
      chanel = build(:chanel)
      expect(chanel).to be_valid
    end

    it 'is not valid without a name' do
      chanel = build(:chanel, name: nil)
      expect(chanel).not_to be_valid
    end

    it 'is not valid with not unique name, case sensetive false' do
      chanel_one = create(:chanel)
      chanel_two = build(:chanel, name: chanel_one.name.swapcase)
      expect(chanel_two).not_to be_valid
    end

    it 'is valid without a description' do
      chanel = build(:chanel, description: nil)
      expect(chanel).to be_valid
    end
  end
end
