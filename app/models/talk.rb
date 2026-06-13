class Talk < ApplicationRecord
  enum :track,
    ai: "ai",
    beautiful_ruby: "beautiful_ruby",
    weird_ruby: "weird_ruby"
  enum :difficulty,
    beginner: "beginner",
    intermediate: "intermediate",
    advanced: "advanced"
end
