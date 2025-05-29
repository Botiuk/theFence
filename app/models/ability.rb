# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    can :read, :main

    return if user.blank?

    can %i[index create], Channel
    can %i[update destroy], Channel do |channel|
      ChannelUser.where(channel_id: channel.id, user_role_in_channel: 'channel_admin').pluck(:user_id).include?(user.id)
    end
    can :show, Channel do |channel|
      ChannelUser.where(channel_id: channel.id).pluck(:user_id).include?(user.id)
    end

    return unless user.admin?

    can :manage, Channel
  end
end
