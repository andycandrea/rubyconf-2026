require_relative "../tool_spec_helper"

RSpec.describe FetchSpeakersTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/speakers" }
  let(:path_param_names) { [] }
  let(:description) { "Returns data for all speakers" }
  let(:execute_params) { {} }
  let(:expected_path) { "/speakers" }

  it_behaves_like "a swagger tool", "get", []
end
