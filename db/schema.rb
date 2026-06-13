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

ActiveRecord::Schema[8.1].define(version: 2026_06_13_181738) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "reviews", comment: "Attendee reviews of conference talks", force: :cascade do |t|
    t.text "body", comment: "Written review text"
    t.datetime "created_at", null: false
    t.integer "rating", null: false, comment: "Rating from 1 to 5"
    t.string "reviewer_name", null: false, comment: "Name of the reviewer"
    t.bigint "talk_id", null: false, comment: "The talk being reviewed"
    t.datetime "updated_at", null: false
    t.index ["talk_id"], name: "index_reviews_on_talk_id"
    t.check_constraint "rating >= 1 AND rating <= 5", name: "reviews_rating_range"
  end

  create_table "speakers", comment: "RubyConf speakers and their profiles", force: :cascade do |t|
    t.text "bio", comment: "Speaker biography for the conference program"
    t.string "company", comment: "Current employer or organization"
    t.datetime "created_at", null: false
    t.string "email", null: false, comment: "Contact email address (unique per speaker)"
    t.string "name", null: false, comment: "Full name of the speaker"
    t.boolean "scholar", default: false, null: false, comment: "Whether the speaker is part of the Scholars program"
    t.datetime "updated_at", null: false
    t.string "website", comment: "Personal or professional website URL"
    t.index ["email"], name: "index_speakers_on_email", unique: true
  end

  create_table "talks", comment: "RubyConf talk submissions and their metadata", force: :cascade do |t|
    t.text "abstract", null: false, comment: "Detailed description of the talk"
    t.boolean "accepted", default: false, null: false, comment: "Whether the talk has been accepted by the program committee"
    t.datetime "created_at", null: false
    t.string "difficulty", null: false, comment: "Difficulty level"
    t.integer "duration_minutes", default: 30, null: false, comment: "Length of the talk in minutes"
    t.boolean "lightning", default: false, null: false, comment: "Whether this is a lightning talk"
    t.datetime "scheduled_at", comment: "Scheduled datetime (if scheduled)"
    t.string "slides_url", comment: "URL to the slide deck"
    t.bigint "speaker_id", null: false, comment: "The speaker presenting this talk"
    t.string "title", null: false, comment: "Title of the talk"
    t.string "track", comment: "Conference track"
    t.datetime "updated_at", null: false
    t.index ["speaker_id"], name: "index_talks_on_speaker_id"
    t.check_constraint "difficulty::text = ANY (ARRAY['beginner'::character varying, 'intermediate'::character varying, 'advanced'::character varying]::text[])", name: "talks_difficulty_values"
    t.check_constraint "track::text = ANY (ARRAY['Living with the Robots'::character varying, 'Beautiful Ruby'::character varying, 'Weird Ruby'::character varying]::text[])", name: "talks_track_values"
  end

  create_table "test_things", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "reviews", "talks"
  add_foreign_key "talks", "speakers"
end
