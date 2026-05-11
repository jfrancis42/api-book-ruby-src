# frozen_string_literal: true

require "rails_helper"

RSpec.describe WebhookSubscription, type: :model do
  subject(:sub) do
    WebhookSubscription.new(
      url:        "https://example.com/hook",
      secret:     "mysecret",
      events:     "repository.created,push",
      repository: build(:repository)
    )
  end

  it "is valid with valid attributes" do
    expect(sub).to be_valid
  end

  it "is invalid without a url" do
    sub.url = nil
    expect(sub).not_to be_valid
  end

  it "is invalid with non-http url" do
    sub.url = "ftp://example.com"
    expect(sub).not_to be_valid
  end

  it "is invalid without a secret" do
    sub.secret = nil
    expect(sub).not_to be_valid
  end

  describe "#subscribed_to?" do
    it "returns true for a listed event" do
      expect(sub.subscribed_to?("repository.created")).to be true
    end

    it "returns false for an unlisted event" do
      expect(sub.subscribed_to?("issue.created")).to be false
    end

    it "returns true for wildcard *" do
      sub.events = "*"
      expect(sub.subscribed_to?("anything")).to be true
    end
  end

  describe "#events_list" do
    it "splits events by comma" do
      expect(sub.events_list).to eq(%w[repository.created push])
    end
  end
end
