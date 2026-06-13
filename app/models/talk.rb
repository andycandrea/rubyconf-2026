class Talk < ApplicationRecord
  enum :track,
    ai: "ai",
    beautiful_ruby: "beautiful_ruby",
    weird_ruby: "weird_ruby"
  enum :difficulty,
    beginner: "beginner",
    intermediate: "intermediate",
    advanced: "advanced"

  validates :abstract, presence: true
  validates :difficulty, presence: true
  validates :title, presence: true

  validates :duration, numericality: true

  validates :accepted, comparison: {other_than: nil}
  validates :lightning, comparison: {other_than: nil}

  belongs_to :speaker
  has_many :reviews
end
