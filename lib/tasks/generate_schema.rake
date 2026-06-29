require Rails.root.join("config/initializers/00_eager_load_models.rb")
require Rails.root.join("app/services/schema_converter.rb")

namespace :schema do
  desc "Generate an Open API schema based on the Rails schema"
  task generate: :environment do
    complete_schema = {
      openapi: "3.1.1",
      info: {
        title: "CRUD API",
        version: "v1"
      },
      paths: {}
    }

    ApplicationRecord.descendants.sort_by(&:name).each do |model|
      model_name = model.model_name
      url_helpers = Rails.application.routes.url_helpers
      converter = SchemaConverter.new(model)

      id_param = {
        name: "id",
        in: "path",
        description: "#{model_name.human} ID",
        required: true,
        schema: {type: "number"}
      }
      error_schema = {
        "application/json": {
          schema: {
            type: "object",
            properties: {
              errors: {
                type: "array",
                items: {type: "string"}
              }
            }
          }
        }
      }

      # Show
      show_schema = converter.for_single_record(exclude_non_writable: false)
      show_endpoint_schema = {
        summary: "Get a specific #{model_name.singular}",
        description: "Returns data for a specific #{model_name.singular}",
        parameters: [id_param],
        responses: {
          "200": {
            description: "#{model_name.human} found",
            content: {
              "application/json": {
                schema: show_schema
              }
            }
          }
        }
      }

      # Update
      update_endpoint_schema = {
        summary: "Update #{model_name.singular}",
        description: "Updates and returns data for #{model_name.singular}",
        parameters: [id_param],
        requestBody: converter.request_body,
        responses: {
          "200": {
            description: "Updated #{model_name.singular}",
            content: {
              "application/json": {
                schema: show_schema
              }
            }
          },
          "422": {
            description: "Failed to update #{model_name.singular}",
            content: error_schema
          }
        }
      }

      # Destroy
      destroy_endpoint_schema = {
        summary: "Delete #{model_name.singular}",
        description: "Deletes a specific #{model_name.singular}",
        parameters: [id_param],
        responses: {
          "204": {
            description: "Successfully deleted #{model_name.singular}"
          },
          "422": {
            description: "Failed to delete #{model_name.singular}",
            content: error_schema
          }
        }
      }

      show_path = url_helpers.public_send(
        "#{model_name.singular_route_key}_path",
        id: "id"
      ).gsub(/id\z/, "{id}")
      complete_schema[:paths][show_path] = {
        get: show_endpoint_schema,
        patch: update_endpoint_schema,
        put: update_endpoint_schema,
        delete: destroy_endpoint_schema
      }

      # Index
      index_schema = converter.for_collection
      index_endpoint_schema = {
        summary: "Get all #{model_name.plural}",
        description: "Returns data for all #{model_name.plural}",
        parameters: [],
        responses: {
          "200": {
            description: "All #{model_name.plural} found",
            content: {
              "application/json": {
                schema: index_schema
              }
            }
          }
        }
      }

      # Create
      create_endpoint_schema = {
        summary: "Create new #{model_name.singular}",
        description: "Creates and returns data for new #{model_name.singular}",
        parameters: [],
        requestBody: converter.request_body,
        responses: {
          "201": {
            description: "Created #{model_name.singular}",
            content: {
              "application/json": {
                schema: show_schema
              }
            }
          },
          "422": {
            description: "Failed to create #{model_name.singular}",
            content: error_schema
          }
        }
      }
      index_path = url_helpers.public_send("#{model_name.route_key}_path")
      complete_schema[:paths][index_path] = {
        get: index_endpoint_schema,
        post: create_endpoint_schema
      }
    end

    path = Rails.root.join("swagger/crud/swagger.json")
    File.write(path, complete_schema.to_json)
  end
end
