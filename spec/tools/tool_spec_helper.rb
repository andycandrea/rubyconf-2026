# Lightweight helper for tool specs that doesn't require a database connection.
# Loads only what the generator and base class need, then generates the tool
# constants once before the suite runs.
require "active_support/all"
require "ruby_llm"

root = File.expand_path("../..", __dir__)
require "#{root}/lib/swagger_tool"
require "#{root}/lib/tool_generator"
require "#{root}/spec/support/shared_examples/swagger_tool_examples"

# Generate tool constants immediately so they are available when RSpec loads
# each spec file and evaluates `RSpec.describe FetchReviewsTool`.
ToolGenerator.new(
  swagger_path: "#{root}/swagger/crud/swagger.json",
  api_base_url: "http://localhost:3001"
).generate_tools
