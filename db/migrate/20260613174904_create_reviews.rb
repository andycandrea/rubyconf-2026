class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    table_comment = "Attendee reviews of conference talks"
    create_table :reviews, comment: table_comment do |t|
      t.references :talk,
        null: false,
        foreign_key: true,
        comment: "The talk being reviewed"
      t.integer :rating, null: false, comment: "Rating from 1 to 5"
      t.text :body, comment: "Written review text"
      t.string :reviewer_name, null: false, comment: "Name of the reviewer"

      t.timestamps
    end

    add_check_constraint :reviews,
      "rating >= 1 AND rating <= 5",
      name: "reviews_rating_range"
  end
end
