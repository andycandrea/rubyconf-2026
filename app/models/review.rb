class Review < ApplicationRecord
  validates :rating, numericality: {in: 1..5}
  validates :reviewer_name, presence: true

  belongs_to :talk
end
