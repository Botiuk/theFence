# frozen_string_literal: true

class PrivateChatMessageValidator < ActiveModel::Validator
  def validate(rec)
    private_chat = PrivateChat.where(id: rec.private_chat_id, user_send_id: rec.user_id)
                              .or(PrivateChat.where(id: rec.private_chat_id, user_received_id: rec.user_id)).first
    rec.errors.add :base, I18n.t('validation.private_chat_message.not_exsist') if private_chat.blank?
  end
end
