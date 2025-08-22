# frozen_string_literal: true

class ChatsController < ApplicationController
  before_action :set_chat, only: %i[edit update show chat_archived_messages]
  before_action :cheking_user_in_chat, only: %i[show chat_archived_messages]
  after_action :cheking_chat_invite, only: %i[create update]
  authorize_resource

  def index
    chat_user_chat_ids = ChatUser.where(user_id: current_user.id).pluck(:chat_id)
    @q = if current_user.admin?
           Chat.includes(:chat_users, :deleted_chat).where(chat_type: 'public_chat').where.not(id: chat_user_chat_ids)
               .chats_ordered.ransack(params[:q])
         else
           Chat.includes(:chat_users, :deleted_chat).where(chat_type: 'public_chat', chat_status: 'active')
               .where.not(id: chat_user_chat_ids).chats_ordered.ransack(params[:q])
         end
    @pagy, @chats = pagy(@q.result(distinct: true), limit: 30)
    @user_banned_in_chats = ChatBannedUser.where(banned_user_id: current_user.id).pluck(:chat_id)
  end

  def show
    @chat_user = ChatUser.where(chat_id: @chat.id, user_id: current_user.id).last
    @chat_banned_user = ChatBannedUser.where(chat_id: @chat.id, banned_user_id: current_user.id).last
    messages = Message.includes(:chat).where(chat_id: @chat.id, created_at: 7.days.ago...).order(:created_at)
    redirect_to_pagy_last_page(messages)
    @chat_invite = ChatInvite.where(chat_id: @chat.id).last if @chat.invite_type == 'with_invite'
  end

  def new
    @chat = Chat.new
  end

  def edit; end

  def create
    @chat = Chat.new(chat_params)
    if @chat.save
      ChatUser.create(chat_id: @chat.id, user_id: current_user.id, user_role_in_chat: 'chat_admin')
      redirect_to chat_path(@chat), notice: t('notice.create.chat')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @chat.update(chat_params)
      redirect_to chat_path(@chat), notice: t('notice.update.chat')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def my_chats
    if params[:filter].present? && %w[admin moderator user].include?(params[:filter])
      filter_my_chats('chat_admin', params[:search]) if params[:filter] == 'admin'
      filter_my_chats('chat_moderator', params[:search]) if params[:filter] == 'moderator'
      filter_my_chats('chat_user', params[:search]) if params[:filter] == 'user'
      @user_banned_in_chats = ChatBannedUser.where(banned_user_id: current_user.id).pluck(:chat_id)
    else
      redirect_to chats_path
    end
  end

  def chat_archived_messages
    redirect_to root_path, alert: t('alert.cancan_access_denied') if @chat_user.blank? || @chat_banned_user.present?
    return unless params[:start_date].present? && params[:end_date].present?

    if params[:start_date] > params[:end_date]
      params[:start_date], params[:end_date] = params[:end_date], params[:start_date]
    end
    messages = Message.includes(:chat).where(chat_id: @chat.id,
                                             created_at: params[:start_date]..params[:end_date]).order(:created_at)
    redirect_to_pagy_last_page(messages)
  end

  private

  def cheking_chat_invite
    chat_invite = ChatInvite.where(chat_id: @chat.id).last
    if @chat.invite_type == 'with_invite'
      return if chat_invite.present?

      ChatInvite.create(chat_id: @chat.id, invite_key: "#{@chat.id}#{SecureRandom.base64(10)}")
    elsif chat_invite.present?
      chat_invite.destroy
    end
  end

  def filter_my_chats(user_role, search)
    if search.present?
      @pagy, @chats = pagy(Chat.filter_chats_search(current_user.id, user_role, search), limit: 30)
    else
      @pagy, @chats = pagy(Chat.filter_chats(current_user.id, user_role), limit: 30)
    end
  end

  def redirect_to_pagy_last_page(messages)
    @pagy, @messages = if (messages.count.to_f / 10).ceil.positive?
                         pagy(messages, page: params[:page] || (messages.count.to_f / 10).ceil, limit: 10)
                       else
                         pagy(messages, limit: 10)
                       end
  end

  def cheking_user_in_chat
    @chat_user = ChatUser.where(chat_id: @chat.id, user_id: current_user.id).last
    @chat_banned_user = ChatBannedUser.where(chat_id: @chat.id, banned_user_id: current_user.id).last
  end

  def set_chat
    @chat = Chat.find(params[:id])
  end

  def chat_params
    params.expect(chat: %i[name description chat_type invite_type message_type chat_status filter search start_date
                           end_date])
  end
end
