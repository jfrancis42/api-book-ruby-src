# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::AuthenticatedClient do
  let(:token) { "test_token_abc123" }
  subject(:client) { described_class.new(token: token) }

  describe "#me" do
    before do
      stub_request(:get, "https://api.github.com/user")
        .with(
          headers: {
            "Authorization" => "Bearer test_token_abc123"
          }
        )
        .to_return(
          status: 200,
          body: JSON.generate(login: "testuser"),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "returns the authenticated user hash" do
      expect(client.me[:login]).to eq("testuser")
    end
  end

  describe "#initialized_with_token?" do
    it "returns true" do
      expect(client.initialized_with_token?).to be true
    end
  end

  describe "#valid?" do
    context "when the token is valid" do
      before do
        stub_request(:get, "https://api.github.com/user")
          .to_return(
            status: 200,
            body: JSON.generate(login: "testuser"),
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "returns true" do
        expect(client.valid?).to be true
      end
    end

    context "when the token is invalid" do
      before do
        stub_request(:get, "https://api.github.com/user")
          .to_return(
            status: 401,
            body: JSON.generate(message: "Bad credentials"),
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "returns false" do
        expect(client.valid?).to be false
      end
    end
  end

  describe "#scopes" do
    before do
      stub_request(:get, "https://api.github.com/user")
        .to_return(
          status: 200,
          body: JSON.generate(login: "testuser"),
          headers: {
            "Content-Type"    => "application/json",
            "X-OAuth-Scopes"  => "repo, read:user, gist"
          }
        )
    end

    it "returns an array of scope strings" do
      expect(client.scopes).to eq(["repo", "read:user", "gist"])
    end
  end

  describe "initialization" do
    it "raises ArgumentError when token is empty" do
      expect {
        described_class.new(token: "")
      }.to raise_error(ArgumentError, /token required/)
    end

    it "raises ArgumentError when token is nil" do
      expect {
        described_class.new(token: nil)
      }.to raise_error(ArgumentError, /token required/)
    end
  end

  describe ".from_env" do
    context "when GITHUB_TOKEN is not set" do
      around do |example|
        old = ENV.delete("GITHUB_TOKEN")
        example.run
        ENV["GITHUB_TOKEN"] = old if old
      end

      it "raises ConfigurationError" do
        expect {
          described_class.from_env
        }.to raise_error(
          GitHub::ConfigurationError,
          /GITHUB_TOKEN/
        )
      end
    end

    context "when GITHUB_TOKEN is set" do
      around do |example|
        old = ENV["GITHUB_TOKEN"]
        ENV["GITHUB_TOKEN"] = "env_token_xyz"
        example.run
        ENV["GITHUB_TOKEN"] = old
      end

      it "returns a client instance" do
        stub_request(
          :get, "https://api.github.com/user"
        ).to_return(
          status: 200,
          body: JSON.generate(login: "envuser"),
          headers: { "Content-Type" => "application/json" }
        )
        c = described_class.from_env
        expect(c).to be_a(described_class)
      end
    end
  end
end
