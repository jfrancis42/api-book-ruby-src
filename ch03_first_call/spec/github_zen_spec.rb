# frozen_string_literal: true

require "webmock/rspec"
require_relative "../lib/github_zen"

RSpec.describe GitHub::ZenClient do
  subject(:client) { described_class.new }

  describe "#zen" do
    let(:quote) { "Approachable is better than simple." }

    before do
      stub_request(:get, "https://api.github.com/zen")
        .to_return(
          status: 200,
          body: quote,
          headers: { "Content-Type" => "text/plain" }
        )
    end

    it "returns a zen quote string" do
      expect(client.zen).to eq(quote)
    end

    it "makes a GET request to /zen" do
      client.zen
      expect(
        a_request(:get, "https://api.github.com/zen")
      ).to have_been_made.once
    end

    it "records the status code" do
      client.zen
      expect(client.status).to eq(200)
    end
  end

  describe "#user_info" do
    let(:user_body) do
      JSON.generate(
        login: "matz",
        name: "Yukihiro Matsumoto",
        public_repos: 42
      )
    end

    before do
      stub_request(:get, "https://api.github.com/users/matz")
        .to_return(
          status: 200,
          body: user_body,
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "returns a hash with symbol keys" do
      result = client.user_info("matz")
      expect(result).to be_a(Hash)
      expect(result[:login]).to eq("matz")
      expect(result[:name]).to eq("Yukihiro Matsumoto")
      expect(result[:public_repos]).to eq(42)
    end

    it "records the 200 status code" do
      client.user_info("matz")
      expect(client.status).to eq(200)
    end
  end

  describe "#status" do
    it "is nil before any request" do
      expect(client.status).to be_nil
    end

    it "reflects the most recent response status" do
      stub_request(:get, "https://api.github.com/zen")
        .to_return(status: 200, body: "ok")
      client.zen
      expect(client.status).to eq(200)
    end
  end
end
