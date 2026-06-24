module Crudable
  extend ActiveSupport::Concern

  included do
    before_action :set_record, only: %i[show update destroy]

    def index
      @records = model.all

      render json: @records
    end

    def show
      render json: @record
    end

    def create
      @record = model.new(model_params)

      if valid_request? && @record.save
        render json: @record, status: :created, location: @record
      else
        render json: {errors: request_errors}, status: :unprocessable_content
      end
    end

    def update
      if valid_request? && @record.update(model_params)
        render json: @record
      else
        render json: {errors: request_errors}, status: :unprocessable_content
      end
    end

    def destroy
      if @record.destroy
        render json: {success: true}
      else
        render json: {errors: request_errors}, status: :unprocessable_content
      end
    end

    private

    def set_record
      @record = model.find(params.expect(:id))
    end

    def model_params
      params
        .require(model.model_name.param_key)
        .permit(*(model.column_names - %w[id created_at updated_at]))
    end

    def valid_request?
      schema = SchemaConverter.new(model).for_single_record
      schema_errors = JSONSchemer
        .schema(schema)
        .validate(model_params.to_unsafe_h)
        .to_a
      return true if schema_errors.none?

      @schema_errors = schema_errors.pluck("error")
      false
    end

    def request_errors
      @record.errors.full_messages + (@schema_errors || [])
    end

    def model
      raise NotImplementedError
    end
  end
end
