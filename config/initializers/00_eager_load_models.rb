# Models must be fully loaded for the other initializers to function properly

# ApplicationRecord must be loaded first
require Rails.root.join("app/models/application_record.rb")

Rails.root.join("app/models").children.select(&:file?).each do |file|
  require(file)
end
