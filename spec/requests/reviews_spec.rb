require "rails_helper"

RSpec.describe "Reviews", type: :request do
  include_examples "a CRUD controller", Review
end
