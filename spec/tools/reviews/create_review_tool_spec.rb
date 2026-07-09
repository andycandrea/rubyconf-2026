require_relative "../tool_spec_helper"

RSpec.describe CreateReviewTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/reviews" }
  let(:path_param_names) { [] }
  let(:description) { "Creates and returns data for new review" }
  let(:execute_params) { {rating: 4, reviewer_name: "Bob", talk_id: 1} }
  let(:expected_path) { "/reviews" }

  it_behaves_like "a swagger tool", "post", %w[rating reviewer_name talk_id]
end
