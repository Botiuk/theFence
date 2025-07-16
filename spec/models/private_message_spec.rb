# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PrivateMessage do
  it 'is valid with valid attributes' do
    private_message = build(:private_message)
    expect(private_message).to be_valid
  end

  it 'is not valid without a user_send_id' do
    private_message = build(:private_message, user_send_id: nil)
    expect(private_message).not_to be_valid
  end

  it 'is not valid without a user_received_id' do
    private_message = build(:private_message, user_received_id: nil)
    expect(private_message).not_to be_valid
  end

  it 'is not valid without a message_text' do
    private_message = build(:private_message, message_text: nil)
    expect(private_message).not_to be_valid
  end
end
