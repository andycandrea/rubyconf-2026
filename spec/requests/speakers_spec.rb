require "rails_helper"

RSpec.describe "Speakers", type: :request do
  include_examples "a CRUD controller", Speaker
end
