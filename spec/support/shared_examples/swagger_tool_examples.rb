# Shared examples for dynamically generated SwaggerTool subclasses.
#
# Block params (needed at group-definition time):
#   - http_method      [String] "get", "post", "patch", or "delete"
#   - required_params  [Array]  expected required param names (strings), or []
#
# Required lets (needed at example-run time):
#   - tool_class       [Class]  the generated constant, e.g. FetchSpeakersTool
#   - path_template    [String] e.g. "/speakers/{id}"
#   - path_param_names [Array]  e.g. ["id"], or []
#   - description      [String] expected tool description
#   - execute_params   [Hash]   keyword args to pass to #execute (symbol keys)
#   - expected_path    [String] resolved path after param interpolation
RSpec.shared_examples "a swagger tool" do |http_method, required_params = []|
  subject { tool_class.new }

  let(:faraday_connection) { instance_double(Faraday::Connection) }
  let(:success_response) do
    instance_double(
      Faraday::Response,
      status: 200,
      success?: true,
      body: '{"id":1}'
    )
  end
  let(:error_response) do
    instance_double(
      Faraday::Response,
      status: 422,
      success?: false,
      body: '{"errors":["is invalid"]}'
    )
  end

  before do
    allow(Faraday).to receive(:new).and_return(faraday_connection)
    allow(faraday_connection).to receive(http_method.to_sym)
      .and_return(success_response)
  end

  describe "class metadata" do
    it "has the correct HTTP method" do
      expect(tool_class.http_method_name).to eq(http_method)
    end

    it "has the correct path template" do
      expect(tool_class.path_template).to eq(path_template)
    end

    it "has the correct path parameter names" do
      expect(tool_class.path_param_names).to eq(path_param_names)
    end

    it "has the expected description" do
      expect(tool_class.description).to eq(description)
    end
  end

  describe "parameter schema" do
    it "returns a JSON Schema object" do
      expect(subject.params_schema).to include("type" => "object")
    end

    if required_params.any?
      it "declares the expected required params" do
        expect(subject.params_schema.fetch("required", [])).to include(
          *required_params
        )
      end
    end
  end

  describe "#execute" do
    it "calls #{http_method.upcase} on the resolved path" do
      expect(faraday_connection).to receive(http_method.to_sym) do |path, *|
        expect(path).to eq(expected_path)
        success_response
      end
      subject.execute(**execute_params)
    end

    it "returns a success hash on a successful response" do
      result = subject.execute(**execute_params)
      expect(result).to include(success: true, status: 200)
    end

    it "returns a failure hash on an error response" do
      allow(faraday_connection).to receive(http_method.to_sym).and_return(error_response)
      result = subject.execute(**execute_params)
      expect(result).to include(success: false, status: 422)
    end

    it "returns an error hash on a connection failure" do
      allow(faraday_connection).to receive(http_method.to_sym)
        .and_raise(Faraday::ConnectionFailed.new("connection refused"))
      result = subject.execute(**execute_params)
      expect(result).to eq({error: "connection refused"})
    end
  end
end
