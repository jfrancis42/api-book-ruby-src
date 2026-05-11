# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::PaginatedClient do
  subject(:client) { described_class.new }
  let(:base) { "https://api.github.com" }

  describe "#parse_links" do
    it "parses next and last from Link header" do
      header = '<https://api.github.com/issues?page=2>; ' \
               'rel="next", ' \
               '<https://api.github.com/issues?page=5>; ' \
               'rel="last"'
      result = client.parse_links(header)
      expect(result[:next]).to include("page=2")
      expect(result[:last]).to include("page=5")
    end

    it "returns empty hash for nil header" do
      expect(client.parse_links(nil)).to eq({})
    end

    it "handles header with normal format" do
      header = '<https://example.com?page=2>; rel="next"'
      result = client.parse_links(header)
      expect(result[:next]).to include("page=2")
    end
  end

  describe "#get_all" do
    let(:page1_items) do
      (1..10).map { |i| { id: i, name: "item#{i}" } }
    end
    let(:page2_items) do
      (11..20).map { |i| { id: i, name: "item#{i}" } }
    end

    let(:page1_link) do
      '<https://api.github.com/repos/r/r/issues' \
      '?page=2&per_page=100>; rel="next"'
    end

    before do
      stub_request(:get, "#{base}/repos/r/r/issues")
        .with(query: hash_including(per_page: "100"))
        .to_return(
          status: 200,
          body: JSON.generate(page1_items),
          headers: {
            "Content-Type" => "application/json",
            "Link"         => page1_link
          }
        )

      stub_request(
        :get,
        "#{base}/repos/r/r/issues?page=2&per_page=100"
      ).to_return(
        status: 200,
        body: JSON.generate(page2_items),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "returns all items across all pages" do
      result = client.get_all("/repos/r/r/issues")
      expect(result.length).to eq(20)
    end

    it "returns items from both pages" do
      result = client.get_all("/repos/r/r/issues")
      expect(result.first[:id]).to eq(1)
      expect(result.last[:id]).to eq(20)
    end
  end

  describe "#count_all_pages" do
    let(:page1_link) do
      '<https://api.github.com/repos/r/r/issues' \
      '?page=2&per_page=100>; rel="next"'
    end
    let(:page2_link) do
      '<https://api.github.com/repos/r/r/issues' \
      '?page=3&per_page=100>; rel="next"'
    end

    before do
      stub_request(:get, "#{base}/repos/r/r/issues")
        .with(query: hash_including(per_page: "100"))
        .to_return(
          status: 200,
          body: JSON.generate(Array.new(10) { |i| { id: i } }),
          headers: {
            "Content-Type" => "application/json",
            "Link"         => page1_link
          }
        )
      stub_request(
        :get,
        "#{base}/repos/r/r/issues?page=2&per_page=100"
      ).to_return(
        status: 200,
        body: JSON.generate(Array.new(10) { |i| { id: i } }),
        headers: {
          "Content-Type" => "application/json",
          "Link"         => page2_link
        }
      )
      stub_request(
        :get,
        "#{base}/repos/r/r/issues?page=3&per_page=100"
      ).to_return(
        status: 200,
        body: JSON.generate(Array.new(5) { |i| { id: i } }),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "returns total count across all pages" do
      expect(
        client.count_all_pages("/repos/r/r/issues")
      ).to eq(25)
    end
  end
end
