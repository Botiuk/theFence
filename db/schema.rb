# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_08_11_095850) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "chat_banned_users", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.bigint "banned_user_id", null: false
    t.bigint "who_banned_id", null: false
    t.string "why_banned", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["banned_user_id"], name: "index_chat_banned_users_on_banned_user_id"
    t.index ["chat_id"], name: "index_chat_banned_users_on_chat_id"
    t.index ["who_banned_id"], name: "index_chat_banned_users_on_who_banned_id"
  end

  create_table "chat_invites", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.string "invite_key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_id"], name: "index_chat_invites_on_chat_id"
  end

  create_table "chat_users", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.bigint "user_id", null: false
    t.integer "user_role_in_chat", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "invite_key"
    t.index ["chat_id"], name: "index_chat_users_on_chat_id"
    t.index ["user_id", "chat_id"], name: "index_chat_users_on_user_id_and_chat_id", unique: true
    t.index ["user_id"], name: "index_chat_users_on_user_id"
  end

  create_table "chats", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.integer "chat_type", default: 0, null: false
    t.integer "invite_type", default: 0, null: false
    t.integer "message_type", default: 0, null: false
    t.integer "chat_status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_chats_on_lower_name", unique: true
  end

  create_table "deleted_chats", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_id"], name: "index_deleted_chats_on_chat_id", unique: true
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "chat_id", null: false
    t.bigint "user_id", null: false
    t.text "message_text", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_id"], name: "index_messages_on_chat_id"
    t.index ["user_id"], name: "index_messages_on_user_id"
  end

  create_table "private_chat_messages", force: :cascade do |t|
    t.bigint "private_chat_id", null: false
    t.bigint "user_id", null: false
    t.string "message_text", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["private_chat_id"], name: "index_private_chat_messages_on_private_chat_id"
    t.index ["user_id"], name: "index_private_chat_messages_on_user_id"
  end

  create_table "private_chats", force: :cascade do |t|
    t.bigint "user_send_id", null: false
    t.bigint "user_received_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "send_user_status", default: 0, null: false
    t.integer "received_user_status", default: 0, null: false
    t.index ["user_received_id"], name: "index_private_chats_on_user_received_id"
    t.index ["user_send_id"], name: "index_private_chats_on_user_send_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.integer "role", default: 0, null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "chat_banned_users", "chats"
  add_foreign_key "chat_banned_users", "users", column: "banned_user_id"
  add_foreign_key "chat_banned_users", "users", column: "who_banned_id"
  add_foreign_key "chat_invites", "chats"
  add_foreign_key "chat_users", "chats"
  add_foreign_key "chat_users", "users"
  add_foreign_key "deleted_chats", "chats"
  add_foreign_key "messages", "chats"
  add_foreign_key "messages", "users"
  add_foreign_key "private_chat_messages", "private_chats"
  add_foreign_key "private_chat_messages", "users"
  add_foreign_key "private_chats", "users", column: "user_received_id"
  add_foreign_key "private_chats", "users", column: "user_send_id"
end
