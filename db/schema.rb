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

ActiveRecord::Schema[8.0].define(version: 2026_10_27_100252) do
  create_table "accesses", force: :cascade do |t|
    t.integer "outlet_id", null: false
    t.string "ip_address", limit: 45
    t.string "user_agent", limit: 255
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_accesses_on_created_at"
    t.index ["ip_address", "created_at"], name: "idx_accesses_ip_created"
    t.index ["outlet_id"], name: "index_accesses_on_outlet_id"
  end

  create_table "ai_suggestions", force: :cascade do |t|
    t.integer "review_id", null: false
    t.text "suggested_text", null: false
    t.string "sentiment_detected", limit: 30
    t.integer "tokens_used", default: 0, null: false
    t.string "model_used", limit: 50, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["review_id"], name: "index_ai_suggestions_on_review_id", unique: true
  end

  create_table "outlets", force: :cascade do |t|
    t.integer "tenant_id", null: false
    t.string "name", limit: 150, null: false
    t.string "slug", limit: 100, null: false
    t.text "google_place_url", null: false
    t.text "logo_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_outlets_on_slug", unique: true
    t.index ["tenant_id"], name: "index_outlets_on_tenant_id"
  end

  create_table "reviews", force: :cascade do |t|
    t.integer "outlet_id", null: false
    t.integer "rating", null: false
    t.string "action_taken", limit: 20, null: false
    t.text "comment"
    t.string "customer_name", limit: 100
    t.string "customer_contact", limit: 100
    t.string "status", limit: 20, default: "pending", null: false
    t.string "ip_address", limit: 45
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_reviews_on_created_at"
    t.index ["outlet_id", "ip_address", "created_at"], name: "idx_reviews_outlet_ip_created"
    t.index ["outlet_id"], name: "index_reviews_on_outlet_id"
    t.index ["rating"], name: "index_reviews_on_rating"
    t.index ["status"], name: "index_reviews_on_status"
  end

  create_table "tenant_settings", force: :cascade do |t|
    t.integer "tenant_id", null: false
    t.string "telegram_chat_id", limit: 50
    t.string "telegram_verification_code", limit: 10
    t.boolean "auto_ai_response", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["tenant_id"], name: "index_tenant_settings_on_tenant_id", unique: true
  end

  create_table "tenants", force: :cascade do |t|
    t.string "name", limit: 150, null: false
    t.string "email", limit: 255, null: false
    t.string "password_digest", null: false
    t.string "status", limit: 20, default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_tenants_on_email", unique: true
  end

  add_foreign_key "accesses", "outlets", on_delete: :cascade
  add_foreign_key "ai_suggestions", "reviews", on_delete: :cascade
  add_foreign_key "outlets", "tenants", on_delete: :cascade
  add_foreign_key "reviews", "outlets", on_delete: :cascade
  add_foreign_key "tenant_settings", "tenants", on_delete: :cascade
end
