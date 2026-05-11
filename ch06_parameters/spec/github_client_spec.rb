# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::RepoClient do
  subject(:client) { described_class.new }

  describe "#repos" do
    before do
      stub_request(
        :get, "https://api.github.com/users/matz/repos"
      ).with(query: hash_including(type: "public"))
       .to_return(
         status: 200,
         body: JSON.generate([
           { id: 1, name: "ruby", full_name: "matz/ruby" }
         ]),
         headers: { "Content-Type" => "application/json" }
       )
    end

    it "includes type in query params" do
      result = client.repos("matz")
      expect(result.first[:name]).to eq("ruby")
    end
  end

  describe "#commits" do
    let(:commit_data) do
      [{ sha: "abc123", commit: { message: "fix: bug" } }]
    end

    context "with since and until_date" do
      before do
        stub_request(
          :get,
          "https://api.github.com/repos/ruby/ruby/commits"
        ).with(
          query: hash_including(
            since: "2024-01-01T00:00:00Z",
            until: "2024-12-31T23:59:59Z"
          )
        ).to_return(
          status: 200,
          body: JSON.generate(commit_data),
          headers: { "Content-Type" => "application/json" }
        )
      end

      it "includes since and until in query string" do
        result = client.commits(
          "ruby", "ruby",
          since: "2024-01-01T00:00:00Z",
          until_date: "2024-12-31T23:59:59Z"
        )
        expect(result.first[:sha]).to eq("abc123")
      end
    end

    context "without since or until_date" do
      before do
        stub_request(
          :get,
          "https://api.github.com/repos/ruby/ruby/commits"
        ).with(
          query: { per_page: "30" }
        ).to_return(
          status: 200,
          body: JSON.generate(commit_data),
          headers: { "Content-Type" => "application/json" }
        )
      end

      it "omits since and until from query string" do
        result = client.commits("ruby", "ruby")
        expect(result.length).to eq(1)
      end
    end
  end

  describe "#starred_by" do
    before do
      stub_request(
        :get, "https://api.github.com/users/matz/starred"
      ).with(query: hash_including(per_page: "10"))
       .to_return(
        status: 200,
        body: JSON.generate([
          { full_name: "ruby/ruby" },
          { full_name: "rails/rails" },
          { full_name: "sinatra/sinatra" }
        ]),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "returns an array of full_name strings" do
      result = client.starred_by("matz")
      expect(result).to eq(
        ["ruby/ruby", "rails/rails", "sinatra/sinatra"]
      )
    end
  end
end

RSpec.describe GitHub::SearchClient do
  subject(:client) { described_class.new }

  describe "#code" do
    context "with language and user qualifiers" do
      before do
        stub_request(
          :get, "https://api.github.com/search/code"
        ).with(
          query: { q: "faraday language:ruby user:matz" }
        ).to_return(
          status: 200,
          body: JSON.generate(total_count: 5, items: []),
          headers: { "Content-Type" => "application/json" }
        )
      end

      it "appends language and user qualifiers" do
        result = client.code(
          "faraday", language: "ruby", user: "matz"
        )
        expect(result[:total_count]).to eq(5)
      end
    end

    context "with no qualifiers" do
      before do
        stub_request(
          :get, "https://api.github.com/search/code"
        ).with(
          query: { q: "faraday" }
        ).to_return(
          status: 200,
          body: JSON.generate(total_count: 10, items: []),
          headers: { "Content-Type" => "application/json" }
        )
      end

      it "sends only the base query" do
        result = client.code("faraday")
        expect(result[:total_count]).to eq(10)
      end
    end
  end
end
