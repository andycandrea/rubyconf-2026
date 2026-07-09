require_relative "../tool_spec_helper"

RSpec.describe UpdateTalkTool do
  let(:tool_class) { described_class }
  let(:path_template) { "/talks/{id}" }
  let(:path_param_names) { ["id"] }
  let(:description) { "Updates and returns data for talk" }
  let(:execute_params) do
    {
      id: 1,
      title: "Ruby Metaprogramming",
      abstract: "A deep dive into metaprogramming",
      difficulty: "intermediate",
      lightning: false,
      accepted: true,
      speaker_id: 1
    }
  end
  let(:expected_path) { "/talks/1" }

  it_behaves_like(
    "a swagger tool",
    "patch",
    %w[id abstract accepted difficulty lightning speaker_id title]
  )
end
