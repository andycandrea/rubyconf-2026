require_relative "../tool_spec_helper"

RSpec.describe FetchSpeakerTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/speakers/{id}" }
  let(:path_param_names) { ["id"] }
  let(:description) { "Returns data for a specific speaker" }
  let(:execute_params) { {id: 1} }
  let(:expected_path) { "/speakers/1" }

  it_behaves_like "a swagger tool", "get", %w[id]
end
