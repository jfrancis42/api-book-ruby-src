# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::ParallelClient do
  subject(:client) { described_class.new }
  let(:base) { "https://api.github.com" }

  describe "#fetch_all" do
    before do
      stub_request(:get, "#{base}/users/matz")
        .to_return(
          status: 200,
          body: JSON.generate(login: "matz"),
          headers: { "Content-Type" => "application/json" }
        )
      stub_request(:get, "#{base}/users/dhh")
        .to_return(
          status: 200,
          body: JSON.generate(login: "dhh"),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "returns results in input order" do
      results = client.fetch_all(
        ["/users/matz", "/users/dhh"]
      )
      expect(results[0][:login]).to eq("matz")
      expect(results[1][:login]).to eq("dhh")
    end
  end

  describe "#fetch_all with errors" do
    before do
      stub_request(:get, "#{base}/users/ok1")
        .to_return(
          status: 200,
          body: JSON.generate(login: "ok1"),
          headers: { "Content-Type" => "application/json" }
        )
      stub_request(:get, "#{base}/users/bad1")
        .to_return(status: 500, body: "error",
          headers: { "Content-Type" => "application/json" })
      stub_request(:get, "#{base}/users/bad2")
        .to_return(status: 500, body: "error",
          headers: { "Content-Type" => "application/json" })
    end

    it "counts errors in last batch" do
      client.fetch_all([
        "/users/ok1", "/users/bad1", "/users/bad2"
      ])
      expect(client.last_error_count).to eq(2)
    end
  end

  describe "#repos_for_users" do
    before do
      %w[alice bob carol].each do |login|
        stub_request(
          :get, "#{base}/users/#{login}/repos"
        ).to_return(
          status: 200,
          body: JSON.generate([
            { name: "#{login}-repo" }
          ]),
          headers: { "Content-Type" => "application/json" }
        )
      end
    end

    it "returns a hash of login => repos" do
      result = client.repos_for_users(
        %w[alice bob carol]
      )
      expect(result.keys).to contain_exactly(
        "alice", "bob", "carol"
      )
      expect(result["alice"].first[:name]).to eq(
        "alice-repo"
      )
    end
  end
end
