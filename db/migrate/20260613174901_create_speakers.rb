class CreateSpeakers < ActiveRecord::Migration[8.1]
  def change
    table_comment = "RubyConf speakers and their profiles"
    create_table :speakers, comment: table_comment do |t|
      t.string :name, null: false, comment: "Full name of the speaker"
      t.string :email,
        null: false,
        comment: "Contact email address (unique per speaker)"
      t.text :bio, comment: "Speaker biography for the conference program"
      t.string :company, comment: "Current employer or organization"
      t.string :website, comment: "Personal or professional website URL"
      t.boolean :scholar,
        null: false,
        default: false,
        comment: "Whether the speaker is part of the Scholars program"

      t.timestamps
    end

    add_index :speakers, :email, unique: true
  end
end
