require_relative "../tool_spec_helper"

RSpec.describe FetchReviewsTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/reviews" }
  let(:path_param_names) { [] }
  let(:description) { "Returns data for all reviews" }
  let(:execute_params) { {} }
  let(:expected_path) { "/reviews" }

  it_behaves_like "a swagger tool", "get", []
end
