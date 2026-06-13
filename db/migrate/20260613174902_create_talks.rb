class CreateTalks < ActiveRecord::Migration[8.1]
  def change
    table_comment = "RubyConf talk submissions and their metadata"
    create_table :talks, comment: table_comment do |t|
      t.string :title, null: false, comment: "Title of the talk"
      t.text :abstract, null: false, comment: "Detailed description of the talk"
      t.integer :duration,
        null: false,
        default: 30,
        comment: "Length of the talk in minutes"
      t.string :track, comment: "Conference track"
      t.string :difficulty, null: false, comment: "Difficulty level"
      t.boolean :lightning,
        null: false,
        default: false,
        comment: "Whether this is a lightning talk"
      t.boolean :accepted,
        null: false,
        default: false,
        comment: "Whether the talk has been accepted by the program committee"
      t.datetime :scheduled_at, comment: "Scheduled datetime (if scheduled)"
      t.string :slides_url, comment: "URL to the slide deck"
      t.references :speaker,
        null: false,
        foreign_key: true,
        comment: "The speaker presenting this talk"

      t.timestamps
    end

    add_check_constraint :talks,
      "track IN ('Living with the Robots', 'Beautiful Ruby', 'Weird Ruby')",
      name: "talks_track_values"
    add_check_constraint :talks,
      "difficulty IN ('beginner', 'intermediate', 'advanced')",
      name: "talks_difficulty_values"
  end
end
