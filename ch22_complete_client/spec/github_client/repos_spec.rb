# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../../lib/github_client"

RSpec.describe GitHubClient::Resources::Repos do
  let(:token) { "fake_token" }
  let(:client) { GitHubClient.new(token: token) }

  describe "#get" do
    before do
      stub_get("/repos/ruby/ruby",
        body: { name: "ruby", full_name: "ruby/ruby",
                stargazers_count: 9000 })
    end

    it "returns repo hash" do
      result = client.repos.get("ruby", "ruby")
      expect(result[:full_name]).to eq("ruby/ruby")
    end
  end

  describe "#delete" do
    before { stub_delete("/repos/user/repo") }

    it "returns true on 204" do
      expect(client.repos.delete("user", "repo")).to be true
    end
  end

  describe "#update" do
    before do
      stub_request(:patch,
        "https://api.github.com/repos/user/repo")
        .to_return(
          status: 200,
          body: JSON.generate(
            name: "repo", description: "updated"
          ),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "returns updated repo" do
      result = client.repos.update(
        "user", "repo", description: "updated"
      )
      expect(result[:description]).to eq("updated")
    end
  end
end
