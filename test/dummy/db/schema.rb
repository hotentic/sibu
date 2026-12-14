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

ActiveRecord::Schema[8.1].define(version: 2026_12_11_160000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "sibu_documents", force: :cascade do |t|
    t.integer "user_id"
    t.text "file_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sibu_documents_on_user_id"
  end

  create_table "sibu_images", force: :cascade do |t|
    t.text "metadata"
    t.text "file_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["user_id"], name: "index_sibu_images_on_user_id"
  end

  create_table "sibu_pages", force: :cascade do |t|
    t.string "name"
    t.integer "site_id"
    t.text "metadata"
    t.string "path"
    t.string "template"
    t.jsonb "sections"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "custom_data"
    t.string "kind"
    t.datetime "published_at"
    t.jsonb "categories", default: [], null: false
    t.index ["categories"], name: "index_sibu_pages_on_categories", using: :gin
    t.index ["site_id", "kind", "published_at"], name: "index_sibu_pages_on_site_id_and_kind_and_published_at"
    t.index ["site_id", "path"], name: "index_sibu_pages_on_site_id_and_path"
  end

  create_table "sibu_site_templates", force: :cascade do |t|
    t.string "name"
    t.string "path"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "default_sections"
    t.text "default_pages"
    t.text "default_templates"
    t.text "default_styles"
    t.string "ref"
  end

  create_table "sibu_sites", force: :cascade do |t|
    t.string "name"
    t.integer "site_template_id"
    t.text "metadata"
    t.jsonb "sections"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.string "domain"
    t.text "custom_data"
    t.text "style_data"
    t.string "version"
    t.index ["domain"], name: "index_sibu_sites_on_domain"
  end
end
