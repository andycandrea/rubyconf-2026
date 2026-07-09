RSpec.shared_examples("a CRUD controller") do |model|
  route_key = model.model_name.route_key
  singular_route_key = model.model_name.singular_route_key
  param_key = singular_route_key.to_sym

  converter = SchemaConverter.new(model)
  single_element_schema = converter.for_single_record(
    exclude_non_writable: false
  )
  collection_schema = converter.for_collection
  error_schema = {
    type: "object",
    properties: {errors: {type: "array", items: {type: "string"}}}
  }

  required_writable_column = converter.for_single_record[:required].first

  path "/#{route_key}" do
    get("list #{route_key}") do
      response(200, "successful") do
        let!(:record) { create(param_key) }

        schema(collection_schema)

        run_test! do
          expect(JSON.parse(response.body)).to eq([record.as_json])
        end
      end
    end

    post("create #{singular_route_key}") do
      consumes "application/json"
      parameter name: param_key, in: :body, schema: converter.for_single_record

      response(201, "successful") do
        let(:built_record) { build(param_key) }
        let(param_key) do
          {
            singular_route_key => built_record.as_json.except(
              "id",
              "created_at",
              "updated_at"
            )
          }
        end

        schema(single_element_schema)

        run_test! do
          body = JSON.parse(response.body)
          expect(body.except("id", "created_at", "updated_at")).to eq(
            built_record.as_json.except("id", "created_at", "updated_at")
          )
          expect(body["id"]).to be_present
          expect(body["created_at"]).to be_present
          expect(body["updated_at"]).to be_present
        end
      end

      response(422, "unprocessable") do
        let(param_key) do
          {singular_route_key => {required_writable_column => nil}}
        end

        schema(error_schema)

        run_test!
      end
    end
  end

  path "/#{route_key}/{id}" do
    parameter name: "id", in: :path, type: :string, description: "id"

    get("show #{singular_route_key}") do
      response(200, "successful") do
        let(:id) { record.id }
        let!(:record) { create(param_key) }

        schema(single_element_schema)

        run_test! do
          expect(JSON.parse(response.body)).to eq(record.as_json)
        end
      end
    end

    patch("update #{singular_route_key}") do
      consumes "application/json"
      parameter name: param_key, in: :body, schema: converter.for_single_record

      response(200, "successful") do
        let(:id) { record.id }
        let(param_key) do
          {
            singular_route_key => record.attributes.except(
              "id",
              "created_at",
              "updated_at"
            )
          }
        end
        let!(:record) { create(param_key) }

        schema(single_element_schema)

        run_test! do
          body = JSON.parse(response.body)
          expect(body.except("updated_at")).to eq(
            record.as_json.except("updated_at")
          )
        end
      end

      response(422, "unprocessable") do
        let(:id) { record.id }
        let(param_key) do
          {singular_route_key => {required_writable_column => nil}}
        end
        let!(:record) { create(param_key) }

        schema(error_schema)

        run_test!
      end
    end

    put("update #{singular_route_key}") do
      consumes "application/json"
      parameter name: param_key, in: :body, schema: converter.for_single_record

      response(200, "successful") do
        let(:id) { record.id }
        let(param_key) do
          {
            singular_route_key => record.attributes.except(
              "id",
              "created_at",
              "updated_at"
            )
          }
        end
        let!(:record) { create(param_key) }

        schema(single_element_schema)

        run_test! do
          body = JSON.parse(response.body)
          expect(body.except("updated_at")).to eq(
            record.as_json.except("updated_at")
          )
        end
      end

      response(422, "unprocessable") do
        let(:id) { record.id }
        let(param_key) do
          {singular_route_key => {required_writable_column => nil}}
        end
        let!(:record) { create(param_key) }

        schema(error_schema)

        run_test!
      end
    end

    delete("delete #{singular_route_key}") do
      response(204, "successful") do
        let(:id) { record.id }
        let!(:record) { create(param_key) }

        run_test!
      end
    end
  end
end
