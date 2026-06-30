require "rails_helper"

describe SchemaConverter do
  describe "#for_single_record" do
    subject { described_class.new(Talk) }

    context "without non-writable fields" do
      it "returns a single record schema without writable fields" do
        expect(subject.for_single_record).to eq(
          {
            properties: {
              "title" => {
                type: "string",
                description: "Title of the talk"
              },
              "abstract" => {
                type: "string",
                description: "Detailed description of the talk"
              },
              "duration_minutes" => {
                type: %w[null integer],
                description: "Length of the talk in minutes",
                default: 30
              },
              "track" => {
                type: %w[null string],
                description: "Conference track",
                enum: %w[ai beautiful_ruby weird_ruby]
              },
              "difficulty" => {
                type: "string",
                description: "Difficulty level",
                enum: %w[beginner intermediate advanced]
              },
              "lightning" => {
                type: "boolean",
                description: "Whether this is a lightning talk"
              },
              "accepted" => {
                type: "boolean",
                description: "Whether the talk has been accepted by the program committee"
              },
              "scheduled_at" => {
                type: %w[null string],
                format: "date-time",
                description: "Scheduled datetime (if scheduled)"
              },
              "slides_url" => {
                type: %w[null string],
                description: "URL to the slide deck"
              },
              "speaker_id" => {
                type: "integer",
                description: "The speaker presenting this talk"
              }
            },
            required: %w[abstract accepted difficulty lightning speaker_id title],
            type: "object",
            additionalProperties: false
          }
        )
      end
    end

    context "with non-writable fields" do
      it "returns a single record schema" do
        expect(subject.for_single_record(exclude_non_writable: false)).to eq(
          {
            properties: {
              "id" => {type: "integer"},
              "title" => {
                type: "string",
                description: "Title of the talk"
              },
              "abstract" => {
                type: "string",
                description: "Detailed description of the talk"
              },
              "duration_minutes" => {
                type: %w[null integer],
                description: "Length of the talk in minutes",
                default: 30
              },
              "track" => {
                type: %w[null string],
                description: "Conference track",
                enum: %w[ai beautiful_ruby weird_ruby]
              },
              "difficulty" => {
                type: "string",
                description: "Difficulty level",
                enum: %w[beginner intermediate advanced]
              },
              "lightning" => {
                type: "boolean",
                description: "Whether this is a lightning talk"
              },
              "accepted" => {
                type: "boolean",
                description: "Whether the talk has been accepted by the program committee"
              },
              "scheduled_at" => {
                type: %w[null string],
                format: "date-time",
                description: "Scheduled datetime (if scheduled)"
              },
              "slides_url" => {
                type: %w[null string],
                description: "URL to the slide deck"
              },
              "speaker_id" => {
                type: "integer",
                description: "The speaker presenting this talk"
              },
              "created_at" => {type: "string", format: "date-time"},
              "updated_at" => {type: "string", format: "date-time"}
            },
            required: %w[abstract accepted difficulty lightning speaker_id title],
            type: "object",
            additionalProperties: false
          }
        )
      end
    end
  end

  describe "#for_collection" do
    subject { described_class.new(Speaker) }

    it "returns an array schema" do
      expect(subject.for_collection).to eq(
        {
          type: "array",
          items: {
            properties:
            {
              "id" => {type: "integer"},
              "name" => {
                type: "string",
                description: "Full name of the speaker"
              },
              "email" => {
                type: "string",
                description: "Contact email address (unique per speaker)"
              },
              "bio" => {
                type: %w[null string],
                description: "Speaker biography for the conference program"
              },
              "company" => {
                type: %w[null string],
                description: "Current employer or organization"
              },
              "website" => {
                type: %w[null string],
                description: "Personal or professional website URL"
              },
              "scholar" => {
                type: "boolean",
                description: "Whether the speaker is part of the Scholars program"
              },
              "created_at" => {type: "string", format: "date-time"},
              "updated_at" => {type: "string", format: "date-time"}
            },
            required: %w[email name scholar],
            type: "object",
            additionalProperties: false
          }
        }
      )
    end
  end
end
