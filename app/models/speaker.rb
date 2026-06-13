class Speaker < ApplicationRecord
  validates :email, uniqueness: true, presence: true
  validates :name, presence: true
  validates :scholar, comparison: {other_than: nil}

  has_many :talks
end
