# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::Client do
  subject(:client) { described_class.new }

  describe "#user" do
    let(:user_data) do
      {
        login: "matz",
        name: "Yukihiro Matsumoto",
        email: nil,
        public_repos: 100,
        followers: 5000,
        html_url: "https://github.com/matz"
      }
    end

    before do
      stub_request(:get, "https://api.github.com/users/matz")
        .to_return(
          status: 200,
          body: JSON.generate(user_data),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "returns a GitHubUser struct" do
      result = client.user("matz")
      expect(result).to be_a(GitHubUser)
    end

    it "populates the login field" do
      expect(client.user("matz").login).to eq("matz")
    end

    it "handles nil email without error" do
      result = client.user("matz")
      expect(result.email).to be_nil
    end

    it "populates public_repos" do
      expect(client.user("matz").public_repos).to eq(100)
    end
  end

  describe "#repos" do
    let(:repos_data) do
      [
        {
          id: 1, name: "ruby",
          full_name: "matz/ruby",
          description: "The Ruby language",
          private: false, stargazers_count: 9000,
          forks_count: 500, language: "Ruby",
          html_url: "https://github.com/matz/ruby"
        },
        {
          id: 2, name: "mruby",
          full_name: "matz/mruby",
          description: "Lightweight Ruby",
          private: false, stargazers_count: 4000,
          forks_count: 200, language: "C",
          html_url: "https://github.com/matz/mruby"
        }
      ]
    end

    before do
      stub_request(
        :get, "https://api.github.com/users/matz/repos"
      ).to_return(
        status: 200,
        body: JSON.generate(repos_data),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "returns an array of GitHubRepo structs" do
      result = client.repos("matz")
      expect(result).to be_an(Array)
      expect(result.length).to eq(2)
      expect(result).to all(be_a(GitHubRepo))
    end

    it "maps repo names correctly" do
      names = client.repos("matz").map(&:name)
      expect(names).to eq(["ruby", "mruby"])
    end
  end

  describe "#rate_limit" do
    let(:rate_data) do
      {
        rate: {
          resources: {
            core: { remaining: 4999, limit: 5000 }
          }
        }
      }
    end

    before do
      stub_request(
        :get, "https://api.github.com/rate_limit"
      ).to_return(
        status: 200,
        body: JSON.generate(rate_data),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "returns the core remaining count" do
      expect(client.rate_limit).to eq(4999)
    end

    context "when the response is missing the rate key" do
      before do
        stub_request(
          :get, "https://api.github.com/rate_limit"
        ).to_return(
          status: 200,
          body: JSON.generate({}),
          headers: { "Content-Type" => "application/json" }
        )
      end

      it "returns nil" do
        expect(client.rate_limit).to be_nil
      end
    end
  end
end
