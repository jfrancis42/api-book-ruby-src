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

ActiveRecord::Schema[8.1].define(version: 2026_05_10_220001) do
  create_table "issues", force: :cascade do |t|
    t.integer "author_id", null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.integer "repository_id", null: false
    t.string "state", default: "open", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["author_id"], name: "index_issues_on_author_id"
    t.index ["repository_id", "state"], name: "index_issues_on_repository_id_and_state"
    t.index ["repository_id"], name: "index_issues_on_repository_id"
  end

  create_table "repositories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.integer "owner_id", null: false
    t.boolean "private", default: false, null: false
    t.integer "stars", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["owner_id", "name"], name: "index_repositories_on_owner_id_and_name", unique: true
    t.index ["owner_id"], name: "index_repositories_on_owner_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "login", null: false
    t.string "password_digest"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["login"], name: "index_users_on_login", unique: true
  end

  add_foreign_key "issues", "repositories"
  add_foreign_key "issues", "users", column: "author_id"
  add_foreign_key "repositories", "users", column: "owner_id"
end
