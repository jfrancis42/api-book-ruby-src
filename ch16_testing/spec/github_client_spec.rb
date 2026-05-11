# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::Client do
  let(:token) { "test_token" }
  subject(:client) { described_class.new(token: token) }

  describe "#user using stub helper" do
    before { stub_github_user("matz", public_repos: 42) }

    it "returns the user hash" do
      result = client.user("matz")
      expect(result[:login]).to eq("matz")
      expect(result[:public_repos]).to eq(42)
    end
  end

  describe "#repos using stub helper" do
    before do
      stub_github_repos("matz", [
        { name: "ruby", stargazers_count: 9000 },
        { name: "mruby", stargazers_count: 4000 }
      ])
    end

    it "returns a list of repos" do
      result = client.repos("matz")
      expect(result.length).to eq(2)
      expect(result.first[:name]).to eq("ruby")
    end
  end

  describe "#user returns hash (shared example)" do
    before { stub_github_user("matz") }
    subject { -> { client.user("matz") } }
    it_behaves_like "returns body as hash or array"
  end

  describe "#repos returns array (shared example)" do
    before do
      stub_github_repos("matz", [{ name: "ruby" }])
    end
    subject { -> { client.repos("matz") } }
    it_behaves_like "returns body as hash or array"
  end

  describe "custom matcher" do
    before do
      stub_github_error(
        :get, "/users/nobody",
        status: 404, message: "Not Found"
      )
    end

    it "raises a 404 GitHub error" do
      expect {
        client.user("nobody")
      }.to raise_error { |e|
        expect(e).to be_a_github_error(404)
      }
    end
  end

  describe "#zen" do
    before do
      stub_request(:get,
        "https://api.github.com/zen")
        .to_return(
          status: 200,
          body: "Design for failure.",
          headers: { "Content-Type" => "text/plain" }
        )
    end

    it "returns the zen quote" do
      expect(client.zen).to eq("Design for failure.")
    end
  end
end
