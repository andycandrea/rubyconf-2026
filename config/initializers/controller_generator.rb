require Rails.root.join("app/controllers/application_controller.rb")
require Rails.root.join("app/controllers/concerns/crudable.rb")

ApplicationRecord.descendants.each do |model|
  controller = Class.new(ApplicationController) do
    include Crudable
  end

  controller.define_method(:model) { model }

  Object.const_set("#{model.model_name.name.pluralize}Controller", controller)
end
