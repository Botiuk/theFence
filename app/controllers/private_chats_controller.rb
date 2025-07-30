# frozen_string_literal: true

class PrivateChatsController < ApplicationController
  before_action :set_private_chat, only: %i[update show destroy]
  authorize_resource

  def index
    @q = PrivateChat.includes(:user_send, :user_received).where(user_send_id: current_user.id)
                    .or(PrivateChat.includes(:user_send, :user_received)
                                  .where(user_received_id: current_user.id))
                    .order(:received_user_status, :send_user_status)
                    .ransack(params[:q])
    @pagy, @private_chats = pagy(@q.result(distinct: true), limit: 32)
  end

  def show
    @other_user = if @private_chat.user_send_id == current_user.id
                    @private_chat.user_received
                  else
                    @private_chat.user_send
                  end
    @pagy, @private_chat_messages = pagy(PrivateChatMessage.includes(:private_chat, :user)
                                                           .where(private_chat_id: @private_chat.id)
                                                           .order(:created_at), limit: 10)
  end

  def create
    @private_chat = PrivateChat.new(private_chat_params)
    @private_chat.user_send_id = current_user.id
    return unless @private_chat.save

    redirect_to private_chat_path(@private_chat), notice: t('notice.create.private_chat')
  end

  def update
    return unless @private_chat.update(private_chat_params)

    redirect_to private_chat_path(@private_chat), notice: t('notice.update.private_chat')
  end

  def destroy
    return unless @private_chat.invite_private_chat? && @private_chat.user_send_id == current_user.id

    @private_chat.destroy
    redirect_to private_chats_path, notice: t('notice.destroy.private_chat')
  end

  private

  def set_private_chat
    @private_chat = PrivateChat.find(params[:id])
  end

  def private_chat_params
    params.expect(private_chat: %i[user_send_id user_received_id send_user_status received_user_status])
  end
end
