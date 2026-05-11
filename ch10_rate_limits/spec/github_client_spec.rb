# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::RateLimitClient do
  let(:token) { "fake_token" }
  subject(:client) { described_class.new(token: token) }
  let(:base) { "https://api.github.com" }

  let(:rate_data) do
    {
      rate: {
        resources: {
          core:   { limit: 5000, remaining: 4999,
                    used: 1, reset: Time.now.to_i + 3600 },
          search: { limit: 30, remaining: 29,
                    used: 1, reset: Time.now.to_i + 60 }
        }
      }
    }
  end

  before do
    stub_request(:get, "#{base}/rate_limit")
      .to_return(
        status: 200,
        body: JSON.generate(rate_data),
        headers: { "Content-Type" => "application/json" }
      )
  end

  describe "#rate_limit" do
    it "returns a RateLimitInfo object" do
      info = client.rate_limit
      expect(info).to be_a(GitHub::RateLimitInfo)
    end

    it "parses core remaining" do
      expect(client.rate_limit.remaining).to eq(4999)
    end

    it "parses search remaining" do
      expect(client.rate_limit.search_remaining).to eq(29)
    end
  end

  describe "#remaining" do
    it "returns the core remaining count" do
      expect(client.remaining).to eq(4999)
    end
  end
end

RSpec.describe GitHub::RateLimitInfo do
  let(:future_reset) { Time.now.to_i + 3600 }

  let(:data) do
    {
      rate: {
        resources: {
          core: {
            limit: 5000, remaining: 4999,
            used: 1, reset: future_reset
          }
        }
      }
    }
  end

  subject(:info) { described_class.new(data) }

  describe "#low?" do
    it "is false when remaining >= threshold" do
      expect(info.low?(threshold: 100)).to be false
    end

    context "when remaining is 50" do
      let(:data) do
        { rate: { resources: {
          core: { remaining: 50, reset: future_reset }
        }}}
      end
      it "is true with default threshold of 100" do
        expect(info.low?).to be true
      end
    end
  end

  describe "#wait_seconds" do
    it "returns a positive number when reset is in the future" do
      expect(info.wait_seconds).to be > 0
    end
  end
end

RSpec.describe GitHub::ThrottledClient do
  let(:token) { "fake_token" }
  subject(:client) { described_class.new(token: token) }
  let(:base) { "https://api.github.com" }

  describe "#get with rate limit headers" do
    before do
      stub_request(:get, "#{base}/users/matz")
        .to_return(
          status: 200,
          body: JSON.generate(login: "matz"),
          headers: {
            "Content-Type"          => "application/json",
            "X-RateLimit-Remaining" => "4999",
            "X-RateLimit-Reset"     =>
              (Time.now.to_i + 3600).to_s
          }
        )
    end

    it "returns the response body" do
      result = client.get("/users/matz")
      expect(result[:login]).to eq("matz")
    end

    it "updates rate_limit_summary after the call" do
      client.get("/users/matz")
      summary = client.rate_limit_summary
      expect(summary[:remaining]).to eq(4999)
      expect(summary[:resets_in]).to be > 0
    end
  end

  describe "rate limit pause behavior" do
    let(:past_reset) { Time.now.to_i - 1 }

    it "does not sleep if remaining is above threshold" do
      stub_request(:get, "#{base}/zen")
        .to_return(
          status: 200,
          body: "ok",
          headers: {
            "X-RateLimit-Remaining" => "5000",
            "X-RateLimit-Reset"     => past_reset.to_s
          }
        )

      expect(client).not_to receive(:sleep)
      2.times { client.get("/zen") }
    end
  end
end
