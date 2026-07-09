# Make the model setup work with hot reloading
Rails.application.config.to_prepare do
  Rails.autoloaders.main.eager_load_dir(Rails.root.join("app/models"))

  # One danger with this: we can wind up redefining the same validations on
  # reload. If you ever want to use a pattern like this, you'd want a guard that
  # checks model.validators to see if a corresponding validation was already
  # defined.
  ApplicationRecord.descendants.each do |model|
    model.columns.each do |column|
      # Let's validate that columns with null constraints aren't null
      if column.null == false
        # But if it has a default value, we should allow null
        if column.default.blank? && column.default_function.blank?
          # But timestamps don't have their default populated on the column object
          if column.name != "created_at" && column.name != "updated_at"
            # But foreign keys will already be validated through the association
            if !column.name.ends_with?("_id")
              # But if it's a boolean, we need to allow false
              if column.sql_type_metadata.type == :boolean
                model.validates column.name, exclusion: {in: [nil]}
              else
                # Q: how do we handle non-null columns where things like "" and []
                #    are valid values?
                # A: we don't
                model.validates column.name, presence: true
              end
            end
          end
        end
      end

      model.schema_cache.indexes(model.table_name).each do |db_index|
        next if db_index.columns.exclude?(column.name)

        # Let's add our uniqueness validations to columns with unique indexes
        if db_index.unique
          options = true
          other_columns = db_index.columns - [column.name]
          options = {scoped_to: other_columns} if other_columns.any?

          # Q: how does this handle columns with multiple unique indexes?
          # A: idk
          model.validates column.name, uniqueness: options
          next
        end

        # Let's set up our associations assuming that any column whose name ends
        # in "_id" that has an index denotes a belongs_to relationship
        if db_index.columns == [column.name] && column.name.ends_with?("_id")
          association_name = column.name[0...-3].to_sym
          model.belongs_to(association_name)

          # Since we won't know when looking at the class on the other side of
          # the relationship that it has a has_many, let's set that up now
          other_class = model.reflect_on_association(association_name).class_name
          other_class.constantize.has_many(model.model_name.plural.to_sym)
        end
      end
    end
  rescue ActiveRecord::NoDatabaseError, ActiveRecord::StatementInvalid
    next
  end
end
