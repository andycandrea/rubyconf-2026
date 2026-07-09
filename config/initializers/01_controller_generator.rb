# Make the controller generation work with hot reloading
Rails.application.config.to_prepare do
  Rails.autoloaders.main.eager_load_dir(Rails.root.join("app/controllers"))

  ApplicationRecord.descendants.each do |model|
    controller = Class.new(ApplicationController) do
      include Crudable
    end

    controller.define_method(:model) { model }

    Object.const_set(
      "#{model.model_name.plural.camelize}Controller",
      controller
    )
  end
end
