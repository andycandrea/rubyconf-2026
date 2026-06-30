FactoryBot.define do
  factory :speaker do
    bio { "Conference speaker" }
    company { "Ruby Central" }
    sequence(:email) { |n| "speaker#{n}@dev.null" }
    name { "Speaker Speakersson" }
    scholar { false }
    website { "website.dev" }
  end
end
