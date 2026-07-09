require "rails_helper"

RSpec.describe "Speakers", type: :request do
  it_behaves_like "a CRUD controller", Speaker
end
