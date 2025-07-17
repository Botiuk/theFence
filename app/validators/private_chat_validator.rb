# frozen_string_literal: true

class PrivateChatValidator < ActiveModel::Validator
  def validate(rec)
    private_chat = PrivateChat.where(user_send_id: rec.user_send_id, user_received_id: rec.user_received_id)
                              .or(PrivateChat.where(user_send_id: rec.user_received_id,
                                                    user_received_id: rec.user_send_id)).first
    return unless private_chat.present? && rec.id != private_chat.id

    rec.errors.add :base,
                   I18n.t('validation.private_chat.exsist')
  end
end
