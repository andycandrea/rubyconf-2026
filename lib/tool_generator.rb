# frozen_string_literal: true

require "json"
require_relative "tool_base"

# Generates RubyLLM::Tool subclasses from an OpenAPI 3.1 JSON doc.
#
# One tool class is produced per route, though we skip PUTs in favor of PATCHes
# to eliminate name collisions and don't support HEAD, OPTIONS, TRACE or CONNECT
# in this POC. Class names are derived from the `summary` field. All classes are
# registered as top-level constants, though you'd probably want to namespace
# them in a real app.
#
# For an example of usage, see the swagger_tools initializer.
class ToolGenerator
  SUPPORTED_HTTP_METHODS = %w[get post patch delete].freeze

  attr_reader :swagger, :api_base_url

  # @param swagger_path [String, Pathname] the path to the Swagger doc we want
  #   to generate tools from
  # @param api_base_url [String] e.g. http://localhost:3001
  def initialize(swagger_path:, api_base_url:)
    @swagger = JSON.parse(File.read(swagger_path))
    @api_base_url = api_base_url
  end

  # Generates a RubyLLM::Tool class named after the endpoint's `summary` for
  # each endpoint in the corresponding Swagger doc that has a support HTTP
  # method.
  #
  # @return [void]
  def generate_tools
    swagger["paths"].flat_map do |path_template, methods|
      methods.slice(*SUPPORTED_HTTP_METHODS).map do |http_method, route_doc|
        build_tool_class(path_template, http_method, route_doc)
      end
    end
  end

  private

  def build_tool_class(path_template, http_method, route_doc)
    # Used as the constant name for the tool class we're building
    class_name = derive_class_name(route_doc.fetch("summary"))
    return if class_name.safe_constantize

    # Used to populate the `description` on the tool
    description_text = route_doc["description"] || route_doc["summary"]

    # The path params are the dynamic segments from the route, e.g. {id}
    path_param_names = extract_path_param_names(path_template)

    # Used to define the params on the tool
    schema = build_json_schema(route_doc)
    base_url = api_base_url

    required_params = schema[:required] || []
    optional_params = schema[:properties].keys.map(&:to_s) - required_params

    # The tool class body minus the execute method that we'll define right after
    klass = Class.new(SwaggerTool) do
      description description_text

      params(schema) unless schema[:properties].empty?

      self.http_method_name = http_method
      self.path_template = path_template
      self.api_base_url = base_url
      self.path_param_names = path_param_names
    end

    klass.class_eval(generate_execute(required_params, optional_params))

    # Actually make the class available
    Object.const_set(class_name, klass)
    klass
  end

  # Derives a CamelCase class name from a Swagger route doc's `summary`.
  # e.g. "Fetch reviews" => "FetchReviewsTool"
  def derive_class_name(summary)
    "#{summary.tr(" ", "_").camelize}Tool"
  end

  # Generates the execute method with named kwargs (if any) that calls
  # perform_request from ToolBase. Required params become keyword arg; optional
  # params have default values of `nil`.
  #
  # We _could_ just alias perform_request to execute or even do away with this
  # altogether and just rename perform_request to execute, but this is a little
  # nicer: if you inspect the execute method (e.g.
  # CreateTalkTool.new.method(:execute)), #arity and #parameters return much
  # more helpful information which can be really nice since there's not actual
  # source code to inspect for these tool classes.
  #
  # FetchSpeakersTool: def execute = perform_request
  # CreateReviewTool:  def execute(rating:, reviewer_name:, talk_id:, body: nil)
  #                      perform_request(rating:, ...)
  #                    end
  def generate_execute(required_params, optional_params)
    all_params = required_params + optional_params

    return "def execute = perform_request" if all_params.empty?

    passed_args = all_params.map { |p| "#{p}: #{p}" }.join(", ")

    required_params = required_params.map { |p| "#{p}:" }
    optional_params = optional_params.map { |p| "#{p}: nil" }
    all_params = (required_params + optional_params).join(", ")

    <<~RUBY
      def execute(#{all_params})
        perform_request(#{passed_args})
      end
    RUBY
  end

  # Returns path param names extracted from the path.
  # "/reviews/{id}" => ["id"]
  def extract_path_param_names(path_template)
    path_template.scan(/\{(\w+)\}/).flatten
  end

  # Builds a flat JSON Schema hash (type: "object") covering both path
  # parameters and request body properties for the given route's docs.
  def build_json_schema(route_doc)
    required = []

    # Path/query parameters (e.g. the {id} segment in /speakers/{id}, what the
    # Rails guide calls "dynamic segments"). These live at the top level of
    # the route doc under "parameters".
    parameters = route_doc["parameters"] || []
    props = parameters.each_with_object({}) do |param, schema_def|
      required << param["name"] if param["required"]
      schema_def[param["name"].to_sym] = column_schema(
        param["schema"],
        param["description"]
      )
    end

    # Request body properties (POST/PATCH) like what would be in the strong
    # params (e.g. talk_params) in the controller. These live one level deeper
    # under requestBody. We pass the existing props hash into each_with_object
    # so path and body params are merged into the same schema_def.
    body_schema = route_doc.dig(
      "requestBody",
      "content",
      "application/json",
      "schema"
    )
    if body_schema
      properties = body_schema["properties"] || {}
      properties.each_with_object(props) do |(name, prop_def), schema_def|
        schema_def[name.to_sym] = column_schema(prop_def)
      end

      # Use the set union assignment operator to add the required params without
      # worrying about duplicates or needing a `.uniq` at the end
      required |= body_schema["required"] || []
    end

    schema = {type: "object", properties: props}
    schema[:required] = required unless required.empty?
    schema
  end

  # Builds a property schema hash from a raw OAS property definition,
  # mirroring the structure SchemaConverter produces per column.
  def column_schema(prop_def, description = nil)
    prop_def.symbolize_keys.merge(description:).compact
  end
end
