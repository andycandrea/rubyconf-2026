require "rails_helper"

RSpec.describe Talk, type: :model do
  describe "enums" do
    it do
      is_expected.to define_enum_for(:track).with_values(
        ai: "Living with the Robots",
        beautiful_ruby: "Beautiful Ruby",
        weird_ruby: "Weird Ruby"
      ).backed_by_column_of_type(:string)
    end
    it do
      is_expected.to define_enum_for(:difficulty).with_values(
        beginner: "beginner",
        intermediate: "intermediate",
        advanced: "advanced"
      ).backed_by_column_of_type(:string)
    end
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:abstract) }
    it { is_expected.to validate_presence_of(:difficulty) }
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.not_to allow_value(nil).for(:accepted) }
    it { is_expected.not_to allow_value(nil).for(:lightning) }
  end

  describe "associations" do
    it { is_expected.to belong_to(:speaker).required }
    it { is_expected.to have_many(:reviews) }
  end
end
