# frozen_string_literal: true

class ChannelsController < ApplicationController
  before_action :set_channel, only: %i[edit update show destroy channel_users]
  authorize_resource

  def index
    if current_user.admin?
      @pagy, @channels = pagy(Channel.includes(:channel_users).order(:name), limit: 30)
    else
      @pagy, @channels = pagy(Channel.includes(:channel_users).where(channel_type: 'public_channel').order(:name),
                              limit: 30)
    end
  rescue Pagy::OverflowError
    redirect_to channels_path(page: 1)
  end

  def show
    @channel_user = ChannelUser.where(channel_id: @channel.id, user_id: current_user.id).first
    @messages = Message.where(channel_id: @channel.id).order(:created_at)
  end

  def new
    @channel = Channel.new
  end

  def edit; end

  def create
    @channel = Channel.new(channel_params)
    if @channel.save
      ChannelUser.create(channel_id: @channel.id, user_id: current_user.id, user_role_in_channel: 'channel_admin')
      redirect_to channel_path(@channel), notice: t('notice.create.channel')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @channel.update(channel_params)
      redirect_to channel_path(@channel), notice: t('notice.update.channel')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @channel.destroy
    redirect_to channels_path, notice: t('notice.destroy.channel')
  end

  def channel_users
    @channel_users = ChannelUser.includes(:user).where(channel_id: @channel.id)
  end

  private

  def set_channel
    @channel = Channel.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def channel_params
    params.expect(channel: %i[name description channel_type invite_type message_type channel_status])
  end
end
