FactoryBot.define do
  factory :talk do
    abstract { "A talk about stuff" }
    accepted { true }
    difficulty { "beginner" }
    duration_minutes { 30 }
    lightning { false }
    scheduled_at { 1.week.from_now }
    slides_url { "slides.dev.null" }
    association :speaker, strategy: :create
    title { "The great talk" }
    track { "beautiful_ruby" }
  end
end
