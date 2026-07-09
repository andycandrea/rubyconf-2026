require_relative "../tool_spec_helper"

RSpec.describe CreateSpeakerTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/speakers" }
  let(:path_param_names) { [] }
  let(:description) { "Creates and returns data for new speaker" }
  let(:execute_params) { {name: "Alice", email: "alice@example.com", scholar: false} }
  let(:expected_path) { "/speakers" }

  it_behaves_like "a swagger tool", "post", %w[email name scholar]
end
