require_relative "../tool_spec_helper"

RSpec.describe FetchTalksTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/talks" }
  let(:path_param_names) { [] }
  let(:description) { "Returns data for all talks" }
  let(:execute_params) { {} }
  let(:expected_path) { "/talks" }

  it_behaves_like "a swagger tool", "get", []
end
