# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'PrivateChatMessages' do
  describe 'user participant in private_chat' do
    let(:test_user) { create(:user) }

    before do
      login_as(test_user, scope: :user)
    end

    it 'can POST create' do
      private_chat = create(:private_chat, user_send_id: test_user.id)
      post private_chat_messages_path,
           params: { private_chat_message: attributes_for(:private_chat_message, private_chat_id: private_chat.id,
                                                                                 user_id: test_user.id) }
      expect(response).to redirect_to(private_chat_path(private_chat))
    end
  end
end
