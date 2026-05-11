# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../../lib/github_client"

RSpec.describe GitHubClient::Resources::Issues do
  let(:token) { "fake_token" }
  let(:client) { GitHubClient.new(token: token) }

  describe "#list" do
    before do
      stub_request(:get,
        "https://api.github.com/repos/ruby/ruby/issues")
        .with(query: hash_including(state: "open"))
        .to_return(
          status: 200,
          body: JSON.generate([
            { number: 1, title: "Bug" },
            { number: 2, title: "Feature" }
          ]),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "returns array of issues" do
      result = client.issues.list("ruby", "ruby")
      expect(result.length).to eq(2)
    end
  end

  describe "#close" do
    before do
      stub_request(:patch,
        "https://api.github.com/repos/user/repo/issues/42")
        .with(body: hash_including(state: "closed"))
        .to_return(
          status: 200,
          body: JSON.generate(
            number: 42, state: "closed"
          ),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "closes the issue" do
      result = client.issues.close("user", "repo", 42)
      expect(result[:state]).to eq("closed")
    end
  end
end
