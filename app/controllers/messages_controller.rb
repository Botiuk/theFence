# frozen_string_literal: true

class MessagesController < ApplicationController
  before_action :set_message, only: :destroy
  authorize_resource

  def create
    @message = Message.new(message_params)
    @message.user_id = current_user.id
    if @message.save
      @channel = Channel.find(@message.channel_id)
      redirect_to channel_path(@channel), notice: t('notice.create.message')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    channel = Channel.find(@message.channel_id)
    @message.destroy
    redirect_to channel_path(channel), notice: t('notice.destroy.message')
  end

  private

  def set_message
    @message = Message.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def message_params
    params.expect(message: %i[channel_id user_id message_text])
  end
end
