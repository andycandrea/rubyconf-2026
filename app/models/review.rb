class Review < ApplicationRecord
  validates :rating, numericality: {in: 1..5}
end
