# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::CachingClient do
  subject(:client) { described_class.new }
  let(:base) { "https://api.github.com" }

  describe "#get with ETag caching" do
    let(:user_body) { { login: "matz", name: "Matz" } }

    before do
      # First request returns 200 with ETag
      stub_request(:get, "#{base}/users/matz")
        .to_return(
          status: 200,
          body: JSON.generate(user_body),
          headers: {
            "Content-Type" => "application/json",
            "ETag"         => '"abc123"'
          }
        ).then
        # Second request with ETag returns 304
        .to_return(status: 304, body: "")
    end

    it "returns the body on first request" do
      result = client.get("/users/matz")
      expect(result[:login]).to eq("matz")
    end

    it "returns cached body on 304" do
      client.get("/users/matz")
      result = client.get("/users/matz")
      expect(result[:login]).to eq("matz")
    end
  end

  describe "#cache_stats" do
    let(:user_body) { { login: "matz" } }

    before do
      stub_request(:get, "#{base}/users/matz")
        .to_return(
          status: 200,
          body: JSON.generate(user_body),
          headers: {
            "Content-Type" => "application/json",
            "ETag" => '"abc"'
          }
        ).then
        .to_return(status: 304, body: "")
    end

    it "counts hits and misses" do
      client.get("/users/matz")
      client.get("/users/matz")
      stats = client.cache_stats
      expect(stats[:misses]).to eq(1)
      expect(stats[:hits]).to eq(1)
    end
  end

  describe "#get with Cache-Control max-age" do
    let(:user_body) { { login: "matz" } }

    before do
      stub_request(:get, "#{base}/users/matz")
        .to_return(
          status: 200,
          body: JSON.generate(user_body),
          headers: {
            "Content-Type"  => "application/json",
            "Cache-Control" => "public, max-age=300",
            "ETag"          => '"fresh"'
          }
        )
    end

    it "returns fresh cached response without a new request" do
      client.get("/users/matz")  # populates cache
      client.get("/users/matz")  # should use cache
      expect(
        a_request(:get, "#{base}/users/matz")
      ).to have_been_made.once
    end
  end
end
