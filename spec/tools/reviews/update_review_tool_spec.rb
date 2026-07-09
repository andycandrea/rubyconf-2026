require_relative "../tool_spec_helper"

RSpec.describe UpdateReviewTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/reviews/{id}" }
  let(:path_param_names) { ["id"] }
  let(:description) { "Updates and returns data for review" }
  let(:execute_params) { {id: 1, rating: 4, reviewer_name: "Bob", talk_id: 1} }
  let(:expected_path) { "/reviews/1" }

  it_behaves_like "a swagger tool", "patch", %w[id rating reviewer_name talk_id]
end
