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

ActiveRecord::Schema[8.1].define(version: 2026_06_02_134340) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "call_with_outcomes", force: :cascade do |t|
    t.text "ai_summary"
    t.integer "attempt_number"
    t.boolean "bleeding"
    t.bigint "completed_procedure_id", null: false
    t.datetime "created_at", null: false
    t.integer "duration_seconds"
    t.text "escalation_reason"
    t.boolean "escalation_triggered"
    t.boolean "instructions_understood"
    t.string "language"
    t.boolean "medication_compliant"
    t.integer "pain_score"
    t.string "recording_url"
    t.string "retell_call_id"
    t.datetime "started_at"
    t.integer "status"
    t.boolean "swelling"
    t.string "transcript_url"
    t.datetime "updated_at", null: false
    t.index ["completed_procedure_id"], name: "index_call_with_outcomes_on_completed_procedure_id"
  end

  create_table "completed_procedures", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "language"
    t.bigint "patient_id", null: false
    t.string "patient_phone_number"
    t.bigint "practice_id", null: false
    t.string "procedure_code"
    t.date "procedure_date"
    t.string "procedure_name"
    t.datetime "updated_at", null: false
    t.index ["patient_id"], name: "index_completed_procedures_on_patient_id"
    t.index ["practice_id"], name: "index_completed_procedures_on_practice_id"
  end

  create_table "follow_ups", force: :cascade do |t|
    t.bigint "call_with_outcome_id", null: false
    t.datetime "created_at", null: false
    t.boolean "followed_up"
    t.bigint "patient_id", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["call_with_outcome_id"], name: "index_follow_ups_on_call_with_outcome_id"
    t.index ["patient_id"], name: "index_follow_ups_on_patient_id"
    t.index ["user_id"], name: "index_follow_ups_on_user_id"
  end

  create_table "names", force: :cascade do |t|
    t.boolean "ai_disclaimer_accepted"
    t.string "call_window_end"
    t.string "call_window_start"
    t.boolean "consent_confirmed"
    t.string "contact_email"
    t.datetime "created_at", null: false
    t.string "display_name"
    t.integer "phone_number"
    t.string "region"
    t.boolean "terms_accepted"
    t.string "timezone"
    t.datetime "updated_at", null: false
  end

  create_table "patients", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "language"
    t.string "name"
    t.boolean "opt_in"
    t.string "phone_number"
    t.bigint "practice_id", null: false
    t.datetime "updated_at", null: false
    t.index ["practice_id"], name: "index_patients_on_practice_id"
  end

  create_table "practices", force: :cascade do |t|
    t.boolean "ai_disclaimer_accepted"
    t.time "call_window_end"
    t.time "call_window_start"
    t.boolean "consent_confirmed"
    t.string "contact_email"
    t.datetime "created_at", null: false
    t.string "display_name"
    t.string "name"
    t.string "phone_number"
    t.string "region"
    t.datetime "terms_accepted_at"
    t.string "timezone"
    t.datetime "updated_at", null: false
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.bigint "practice_id"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["practice_id"], name: "index_users_on_practice_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "call_with_outcomes", "completed_procedures"
  add_foreign_key "completed_procedures", "patients"
  add_foreign_key "completed_procedures", "practices"
  add_foreign_key "follow_ups", "call_with_outcomes"
  add_foreign_key "follow_ups", "patients"
  add_foreign_key "follow_ups", "users"
  add_foreign_key "patients", "practices"
  add_foreign_key "users", "practices"
end
