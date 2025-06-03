# frozen_string_literal: true

class ChannelUsersController < ApplicationController
  before_action :set_channel_user, only: %i[update destroy]
  authorize_resource

  def create
    @channel_user = ChannelUser.new(channel_user_params)
    @channel_user.user_id = current_user.id
    if @channel_user.save
      @channel = Channel.find(@channel_user.channel_id)
      redirect_to channel_path(@channel), notice: t('notice.create.channel_user')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @channel_user.update(channel_user_params)
      redirect_to channel_user_path(id: @channel_user.channel_id), notice: t('notice.update.channel_user')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @channel_user.destroy
    redirect_to channels_path, notice: t('notice.destroy.channel_user')
  end

  private

  def set_channel_user
    @channel_user = ChannelUser.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path
  end

  def channel_user_params
    params.expect(channel_user: %i[channel_id user_id user_role_in_channel])
  end
end
