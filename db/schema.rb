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

ActiveRecord::Schema[8.0].define(version: 2025_11_26_151358) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "cats", force: :cascade do |t|
    t.bigint "home_id", null: false
    t.string "name"
    t.text "description"
    t.string "color"
    t.date "first_visit_date"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["home_id"], name: "index_cats_on_home_id"
  end

  create_table "home_memberships", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "home_id", null: false
    t.boolean "ownable", default: false, null: false
    t.datetime "last_accessed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["home_id", "ownable"], name: "index_home_memberships_on_home_id_and_ownable"
    t.index ["home_id"], name: "index_home_memberships_on_home_id"
    t.index ["user_id", "home_id"], name: "index_home_memberships_on_user_id_and_home_id", unique: true
    t.index ["user_id"], name: "index_home_memberships_on_user_id"
  end

  create_table "homes", force: :cascade do |t|
    t.string "name"
    t.string "address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.string "email"
    t.string "password_digest"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.string "access_token"
    t.datetime "access_token_expires_at"
    t.datetime "email_confirmed_at"
    t.string "confirmation_token"
    t.datetime "confirmation_sent_at"
    t.datetime "deleted_at"
    t.index ["access_token"], name: "index_users_on_access_token", unique: true
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["deleted_at"], name: "index_users_on_deleted_at"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "visits", force: :cascade do |t|
    t.bigint "cat_id", null: false
    t.bigint "home_id", null: false
    t.datetime "arrived_at"
    t.datetime "left_at"
    t.integer "duration_minutes"
    t.string "food_amount"
    t.string "food_type"
    t.string "visited_area"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "arrived_registered_by_user_id"
    t.bigint "left_registered_by_user_id"
    t.index ["arrived_registered_by_user_id"], name: "index_visits_on_arrived_registered_by_user_id"
    t.index ["cat_id"], name: "index_visits_on_cat_id"
    t.index ["home_id"], name: "index_visits_on_home_id"
    t.index ["left_registered_by_user_id"], name: "index_visits_on_left_registered_by_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "cats", "homes"
  add_foreign_key "home_memberships", "homes"
  add_foreign_key "home_memberships", "users"
  add_foreign_key "visits", "cats"
  add_foreign_key "visits", "homes"
  add_foreign_key "visits", "users", column: "arrived_registered_by_user_id"
  add_foreign_key "visits", "users", column: "left_registered_by_user_id"
end
