# frozen_string_literal: true

FactoryBot.define do
  factory :issue do
    sequence(:title) { |n| "Issue #{n}" }
    body             { "Issue body text" }
    state            { "open" }
    association :repository
    association :author, factory: :user
  end
end
