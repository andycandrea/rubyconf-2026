module Crudable
  extend ActiveSupport::Concern

  included do
    before_action :set_record, only: %i[show update destroy]

    around_action :validates_response_schema!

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
        render json: @record, status: :ok
      else
        render json: {errors: request_errors}, status: :unprocessable_content
      end
    end

    def destroy
      if @record.destroy
        render status: :no_content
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
      # We shouldn't require every single key on an update
      exclude_required = params[:action].to_s == "update"
      schema = SchemaConverter.new(model).for_single_record(exclude_required:)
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

    # This really doesn't do anything in here since we're already locking down
    # what's returned from the model, but it *can* be useful in less contrived
    # code to ensure that you're only returning what's viewable to a particular
    # user or class of user.
    #
    # Proof of concept; does not account for the unhappy path
    def validates_response_schema!
      yield

      return unless response.successful?
      return if response.body.blank?

      converter = SchemaConverter.new(model)
      schema = case params[:action].to_s
      when "index"
        converter.for_collection
      when "destroy"
        return
      else
        converter.for_single_record(exclude_non_writable: false)
      end

      validation_errors = JSONSchemer
        .schema(schema)
        .validate(JSON.parse(response.body))
        .to_a
        .pluck("error")
      if validation_errors.any?
        raise("Invalid schema: #{validation_errors.join(", ")}")
      end
    end

    def model
      raise NotImplementedError
    end
  end
end
