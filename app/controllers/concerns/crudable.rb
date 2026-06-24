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

      if @record.save
        render json: @record, status: :created, location: @record
      else
        render json: @record.errors, status: :unprocessable_content
      end
    end

    def update
      if @record.update(model_params)
        render json: @record
      else
        render json: @record.errors, status: :unprocessable_content
      end
    end

    def destroy
      @record.destroy!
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

    def model
      raise NotImplementedError
    end
  end
end
