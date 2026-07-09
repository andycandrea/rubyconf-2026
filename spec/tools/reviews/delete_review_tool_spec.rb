require_relative "../tool_spec_helper"

RSpec.describe DeleteReviewTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/reviews/{id}" }
  let(:path_param_names) { ["id"] }
  let(:description) { "Deletes a specific review" }
  let(:execute_params) { {id: 1} }
  let(:expected_path) { "/reviews/1" }

  it_behaves_like "a swagger tool", "delete", %w[id]
end
