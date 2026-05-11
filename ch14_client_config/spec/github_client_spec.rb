# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::Connection do
  let(:token) { "test_token" }

  describe "#timeout" do
    it "returns the configured timeout" do
      conn = described_class.new(token: token, timeout: 5)
      expect(conn.timeout).to eq(5)
    end

    it "defaults to 15" do
      conn = described_class.new(token: token)
      expect(conn.timeout).to eq(15)
    end
  end

  describe "User-Agent header" do
    let(:base) { "https://api.github.com" }

    it "uses default user agent" do
      conn = described_class.new(token: token)
      stub_request(:get, "#{base}/zen")
        .with(headers: {
          "User-Agent" => "ruby-on-the-wire/1.0.0"
        })
        .to_return(status: 200, body: "ok")
      conn.get("/zen")
    end

    it "uses custom user agent" do
      conn = described_class.new(
        token: token, user_agent: "myapp/2.0"
      )
      stub_request(:get, "#{base}/zen")
        .with(headers: { "User-Agent" => "myapp/2.0" })
        .to_return(status: 200, body: "ok")
      conn.get("/zen")
    end
  end
end

RSpec.describe GitHub::Client do
  let(:token) { "test_token" }
  subject(:client) { described_class.new(token: token) }
  let(:base) { "https://api.github.com" }

  describe "#users" do
    it "returns a Users instance" do
      expect(client.users).to be_a(GitHub::Users)
    end
  end

  describe "#repos" do
    it "returns a Repos instance" do
      expect(client.repos).to be_a(GitHub::Repos)
    end
  end

  describe "users delegation" do
    before do
      stub_request(:get, "#{base}/users/matz")
        .to_return(
          status: 200,
          body: JSON.generate(login: "matz"),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "fetches user via users sub-client" do
      result = client.users.get_user("matz")
      expect(result[:login]).to eq("matz")
    end
  end

  describe "repos delegation" do
    before do
      stub_request(:get, "#{base}/users/matz/repos")
        .with(query: hash_including(per_page: "30"))
        .to_return(
          status: 200,
          body: JSON.generate([{ name: "ruby" }]),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "lists repos via repos sub-client" do
      result = client.repos.list("matz")
      expect(result.first[:name]).to eq("ruby")
    end
  end
end
