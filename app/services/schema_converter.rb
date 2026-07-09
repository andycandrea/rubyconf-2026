# Takes an ActiveRecord class and converts it to a JSON Schema- and Open
# API-compatible schema.
#
# Proof of concept; does not currently support all column types, advanced
# features of JSON Schema/Open API or nested associations.
class SchemaConverter
  COLUMN_DETAIL_MAPPING = {
    integer: {type: "integer"},
    string: {type: "string"},
    text: {type: "string"},
    boolean: {type: "boolean"},
    datetime: {type: "string", format: "date-time"}
  }.freeze

  NON_WRITABLE_COLUMNS = %w[id created_at updated_at].freeze

  # @param klass [Class]
  def initialize(klass)
    @klass = klass
  end

  # @param exclude_non_writable [Boolean] whether the resulting schema should
  #   contain non-writable columns (e.g. for use when validating a GET vs a
  #   POST)
  # @param exclude_required [Boolean] whether the resulting schema should
  #   contain required columns (updates, for example, would not require every
  #   column)
  def for_single_record(exclude_non_writable: true, exclude_required: false)
    # The additionalProperties isn't doing much when paired with strong params,
    # but it would be handy otherwise
    to_json_schema(exclude_non_writable, exclude_required).merge(
      type: "object",
      additionalProperties: false
    )
  end

  # Does not take in the `exclude_non_writable` argument assuming we are
  # following the default RESTful routes from Rails where we don't have a bulk
  # create endpoint.
  def for_collection
    {
      type: "array",
      items: for_single_record(exclude_non_writable: false)
    }
  end

  def request_body
    {
      required: true,
      content: {
        "application/json": {
          schema: for_single_record
        }
      }
    }
  end

  private

  def to_json_schema(exclude_non_writable, exclude_required = false)
    required = []
    sorted_columns = @klass.columns.sort_by(&:name)
    props = sorted_columns.each_with_object({}) do |column, schema_definition|
      column_schema = COLUMN_DETAIL_MAPPING[column.sql_type_metadata.type].dup

      if exclude_non_writable && NON_WRITABLE_COLUMNS.include?(column.name)
        next schema_definition
      elsif NON_WRITABLE_COLUMNS.include?(column.name)
        schema_definition[column.name] = column_schema
        next schema_definition
      end

      # Add the description from the column's comment
      column_schema[:description] = column.comment

      # Denote which columns allow null and which are required
      if nullable?(column)
        column_schema[:type] = ["null", column_schema[:type]]
      else
        required << column.name
      end

      # Specify any defaults
      column_schema[:default] = column.default if column.default

      # Specify any enums defined on the model class
      enum = @klass.defined_enums[column.name]
      column_schema[:enum] = enum.keys if enum

      schema_definition[column.name] = column_schema.compact
      schema_definition
    end

    schema = {properties: props}
    schema[:required] = required.sort unless exclude_required
    schema
  end

  def nullable?(column)
    db_allows_null = column.null
    db_sets_value = column.default.present? || column.default_function.present?
    db_allows_null || db_sets_value
  end
end
