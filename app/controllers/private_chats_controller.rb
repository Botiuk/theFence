# frozen_string_literal: true

class PrivateChatsController < ApplicationController
  before_action :set_private_chat, only: %i[update show destroy private_chat_archived_messages]
  before_action :set_other_user, only: %i[show private_chat_archived_messages]
  authorize_resource

  def index
    if params[:search].present?
      @pagy, @private_chats = pagy(PrivateChat.search(params[:search], current_user.id), limit: 32)
    else
      @pagy, @private_chats = pagy(PrivateChat.all_user_private_chat(current_user.id), limit: 32)
    end
  end

  def show
    @other_user = if @private_chat.user_send_id == current_user.id
                    @private_chat.user_received
                  else
                    @private_chat.user_send
                  end
    private_messages = PrivateChatMessage.includes(:private_chat, :user)
                                         .where(private_chat_id: @private_chat.id, created_at: 7.days.ago...)
                                         .order(:created_at)
    redirect_to_pagy_last_page(private_messages)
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

  def private_chat_archived_messages
    return unless params[:start_date].present? && params[:end_date].present?

    if params[:start_date] > params[:end_date]
      params[:start_date], params[:end_date] = params[:end_date], params[:start_date]
    end
    private_messages = PrivateChatMessage.includes(:private_chat, :user)
                                         .where(private_chat_id: @private_chat.id)
                                         .where(created_at: params[:start_date]..params[:end_date])
                                         .order(:created_at)
    redirect_to_pagy_last_page(private_messages)
  end

  private

  def set_other_user
    @other_user = if @private_chat.user_send_id == current_user.id
                    @private_chat.user_received
                  else
                    @private_chat.user_send
                  end
  end

  def redirect_to_pagy_last_page(private_messages)
    @pagy, @private_chat_messages = if (private_messages.count.to_f / 10).ceil.positive?
                                      pagy(private_messages,
                                           page: params[:page] || (private_messages.count.to_f / 10).ceil, limit: 10)
                                    else
                                      pagy(private_messages, limit: 10)
                                    end
  end

  def set_private_chat
    @private_chat = PrivateChat.find(params[:id])
  end

  def private_chat_params
    params.expect(private_chat: %i[user_send_id user_received_id send_user_status received_user_status search])
  end
end
