require "rails_helper"

RSpec.describe "Reviews", type: :request do
  it_behaves_like "a CRUD controller", Review
end
