require "rails_helper"

RSpec.describe "Talks", type: :request do
  include_examples "a CRUD controller", Talk
end
