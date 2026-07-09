require_relative "../tool_spec_helper"

RSpec.describe CreateTalkTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/talks" }
  let(:path_param_names) { [] }
  let(:description) { "Creates and returns data for new talk" }
  let(:execute_params) do
    {
      title: "Ruby Metaprogramming",
      abstract: "A deep dive into metaprogramming",
      difficulty: "intermediate",
      lightning: false,
      accepted: false,
      speaker_id: 1
    }
  end
  let(:expected_path) { "/talks" }

  it_behaves_like(
    "a swagger tool",
    "post",
    %w[abstract accepted difficulty lightning speaker_id title]
  )
end
