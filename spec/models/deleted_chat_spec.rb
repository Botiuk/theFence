# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DeletedChat do
  describe 'validations' do
    it 'is valid with valid attributes' do
      deleted_chat = build(:deleted_chat)
      expect(deleted_chat).to be_valid
    end

    it 'is not valid without a chat_id' do
      deleted_chat = build(:deleted_chat, chat_id: nil)
      expect(deleted_chat).not_to be_valid
    end

    it 'is not valid with not uniq chat_id' do
      deleted_chat_one = create(:deleted_chat)
      deleted_chat_two = build(:deleted_chat, chat_id: deleted_chat_one.chat_id)
      expect(deleted_chat_two).not_to be_valid
    end
  end
end
