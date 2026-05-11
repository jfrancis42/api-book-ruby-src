# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../../lib/github_client"

RSpec.describe GitHubClient::Resources::Users do
  let(:token) { "fake_token" }
  let(:client) { GitHubClient.new(token: token) }

  describe "#get" do
    before do
      stub_get("/users/matz",
        body: { login: "matz", name: "Matz",
                public_repos: 42 })
    end

    it "returns user hash" do
      expect(client.users.get("matz")[:login]).to eq("matz")
    end

    it "returns public_repos" do
      expect(client.users.get("matz")[:public_repos]).to eq(42)
    end
  end

  describe "#me" do
    before do
      stub_get("/user",
        body: { login: "mylogin", name: "Me" })
    end

    it "returns authenticated user" do
      expect(client.users.me[:login]).to eq("mylogin")
    end
  end

  describe "#repos" do
    before do
      stub_request(:get,
        "https://api.github.com/users/matz/repos")
        .with(query: hash_including(per_page: "30"))
        .to_return(
          status: 200,
          body: JSON.generate([
            { name: "ruby" }, { name: "mruby" }
          ]),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "returns array of repos" do
      repos = client.users.repos("matz")
      expect(repos.length).to eq(2)
    end
  end
end
