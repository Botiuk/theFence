# frozen_string_literal: true

class ChatValidator < ActiveModel::Validator
  def validate(rec)
    return unless rec.chat_type == 'private_chat' && rec.invite_type == 'free'

    rec.errors.add :base,
                   I18n.t('validation.chat.private_invite')
  end
end
