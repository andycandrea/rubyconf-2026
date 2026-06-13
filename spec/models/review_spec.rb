require "rails_helper"

RSpec.describe Review, type: :model do
  describe "validations" do
    it { is_expected.to validate_numericality_of(:rating) }
    it { is_expected.to validate_presence_of(:reviewer_name) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:talk).required }
  end
end
