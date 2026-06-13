require "rails_helper"

RSpec.describe Speaker, type: :model do
  describe "validations" do
    subject { described_class.new(name: "Rails Rubysson", email: "foo@bar") }

    it { is_expected.to validate_uniqueness_of(:email) }
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.not_to allow_value(nil).for(:scholar) }
  end

  describe "associations" do
    it { is_expected.to have_many(:talks) }
  end
end
