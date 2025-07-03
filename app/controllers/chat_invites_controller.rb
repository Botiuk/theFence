# frozen_string_literal: true

class ChatInvitesController < ApplicationController
  before_action :set_chat_invite, only: %i[update destroy]
  authorize_resource

  def create
    chat_invite_uniq = ChatInvite.where(chat_id: params[:chat_id]).first
    return if chat_invite_uniq.present?

    @chat_invite = ChatInvite.new(chat_invite_params)
    @chat_invite.invite_key = "#{@chat_invite.chat_id}#{SecureRandom.base64(10)}"
    if @chat_invite.save
      redirect_to chat_path(id: @chat_invite.chat_id), notice: t('notice.create.chat_invite')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @chat_invite.invite_key = "#{@chat_invite.chat_id}#{SecureRandom.base64(10)}"
    if @chat_invite.update(chat_invite_params)
      redirect_to chat_path(id: @chat_invite.chat_id), notice: t('notice.update.chat_invite')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    chat = Chat.find(@chat_invite.chat_id)
    @chat_invite.destroy
    redirect_to chat_path(chat), notice: t('notice.destroy.chat_invite')
  end

  private

  def set_chat_invite
    @chat_invite = ChatInvite.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def chat_invite_params
    params.expect(chat_invite: %i[chat_id invite_key])
  end
end
