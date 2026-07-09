require "rails_helper"

RSpec.describe "Talks", type: :request do
  it_behaves_like "a CRUD controller", Talk
end
