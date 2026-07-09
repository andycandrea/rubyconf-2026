# frozen_string_literal: true

require_relative "../../lib/tool_generator"

Rails.application.config.after_initialize do
  swagger_path = Rails.root.join("swagger/crud/swagger.json")
  api_base_url = ENV.fetch("SWAGGER_TOOLS_API_BASE_URL", "http://localhost:3001")

  generator = ToolGenerator.new(swagger_path:, api_base_url:)
  generator.generate_tools
end
