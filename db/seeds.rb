# frozen_string_literal: true

require 'faker'

case Rails.env
when 'development'

  User.create(
    email: 'svetabotiuk@gmail.com',
    password: ENV.fetch('SEEDS_PASS', nil),
    password_confirmation: ENV.fetch('SEEDS_PASS', nil),
    role: 'admin'
  )

  User.create(
    email: 'user@gmail.com',
    password: ENV.fetch('SEEDS_PASS', nil),
    password_confirmation: ENV.fetch('SEEDS_PASS', nil)
  )

  10.times do
    password = Faker::Internet.password(min_length: 6)
    User.create(
      email: Faker::Internet.unique.email(domain: 'gmail.com'),
      password: password,
      password_confirmation: password
    )
  end

  3.times do
    Chat.create(
      name: Faker::Movie.title
    )
  end

  chat_ids = Chat.ids
  user_ids = User.where(role: 'user').ids
  chat_ids.each do |chat_id|
    user_ids.each do |user_id|
      ChatUser.create(
        chat_id: chat_id,
        user_id: user_id
      )
    end
  end

  test_user = User.where(email: 'user@gmail.com').first
  test_user_chats = ChatUser.where(user_id: test_user.id)
  test_user_chats.each do |test_user_chat|
    test_user_chat.update(user_role_in_chat: 'chat_admin')
  end

  350.times do
    Message.create(
      chat_id: chat_ids.sample,
      user_id: user_ids.sample,
      message_text: Faker::Movie.quote
    )
  end

when 'production'

  user = User.where(email: 'svetabotiuk@gmail.com').first_or_initialize
  user.update!(
    password: ENV.fetch('SEEDS_PASS', nil),
    password_confirmation: ENV.fetch('SEEDS_PASS', nil),
    role: 'admin'
  )

end
