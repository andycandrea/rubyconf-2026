require_relative "../tool_spec_helper"

RSpec.describe FetchTalkTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/talks/{id}" }
  let(:path_param_names) { ["id"] }
  let(:description) { "Returns data for a specific talk" }
  let(:execute_params) { {id: 1} }
  let(:expected_path) { "/talks/1" }

  it_behaves_like "a swagger tool", "get", %w[id]
end
