require_relative "../tool_spec_helper"

RSpec.describe UpdateSpeakerTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/speakers/{id}" }
  let(:path_param_names) { ["id"] }
  let(:description) { "Updates and returns data for speaker" }
  let(:execute_params) { {id: 1, name: "Alice", email: "alice@example.com", scholar: false} }
  let(:expected_path) { "/speakers/1" }

  it_behaves_like "a swagger tool", "patch", %w[id email name scholar]
end
