# frozen_string_literal: true

class ChatsController < ApplicationController
  before_action :set_chat, only: %i[edit update show destroy chat_users]
  after_action :cheking_chat_invite, only: %i[create update]
  authorize_resource

  def index
    if current_user.admin?
      @pagy, @chats = pagy(Chat.includes(:chat_users).order(:name), limit: 30)
    else
      @pagy, @chats = pagy(Chat.includes(:chat_users).where(chat_type: 'public_chat', chat_status: 'active')
                               .order(:name), limit: 30)
    end
    @user_banned_in_chats = ChatBannedUser.where(banned_user_id: current_user.id).pluck(:chat_id)
  end

  def show
    @chat_user = ChatUser.where(chat_id: @chat.id, user_id: current_user.id).last
    @pagy, @messages = pagy(Message.includes(:chat).where(chat_id: @chat.id).order(:created_at), limit: 10)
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

  def destroy
    @chat.destroy
    redirect_to chats_path, notice: t('notice.destroy.chat')
  end

  def chat_users
    @chat_users = ChatUser.includes(:user, :chat).where(chat_id: @chat.id)
                          .order('user_role_in_chat desc', 'users.email')
    @banned_in_chat_users = ChatBannedUser.where(chat_id: @chat.id).pluck(:banned_user_id)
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

  def set_chat
    @chat = Chat.find(params[:id])
  end

  def chat_params
    params.expect(chat: %i[name description chat_type invite_type message_type chat_status])
  end
end
