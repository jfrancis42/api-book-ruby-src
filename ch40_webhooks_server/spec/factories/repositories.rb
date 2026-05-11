# frozen_string_literal: true

FactoryBot.define do
  factory :repository do
    sequence(:name) { |n| "repo-#{n}" }
    description { "A test repository" }
    stars       { 0 }
    private     { false }
    association :owner, factory: :user
  end

  factory :webhook_subscription do
    url    { "https://example.com/hook" }
    secret { "mysecret" }
    events { "repository.created,push" }
    association :repository
  end
end
