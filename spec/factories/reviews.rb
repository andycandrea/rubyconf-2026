FactoryBot.define do
  factory :review do
    body { "Great talk!" }
    rating { 5 }
    reviewer_name { "Ruby Attendee" }
    association :talk, strategy: :create
  end
end
