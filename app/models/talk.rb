class Talk < ApplicationRecord
  enum :track,
    ai: "Living with the Robots",
    beautiful_ruby: "Beautiful Ruby",
    weird_ruby: "Weird Ruby"
  enum :difficulty,
    beginner: "beginner",
    intermediate: "intermediate",
    advanced: "advanced"
end
