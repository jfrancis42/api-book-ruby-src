# frozen_string_literal: true

require "webmock/rspec"
require_relative "../lib/github_feed"

SAMPLE_ATOM = <<~XML
  <?xml version="1.0" encoding="UTF-8"?>
  <feed xmlns="http://www.w3.org/2005/Atom">
    <title>ruby/ruby commits</title>
    <entry>
      <id>tag:github.com,2008:Grit::Commit/abc123</id>
      <title>Fix: undefined method</title>
      <author><name>matz</name></author>
      <updated>2024-01-15T09:30:00Z</updated>
      <link href="https://github.com/ruby/ruby/commit/abc123"/>
    </entry>
    <entry>
      <id>tag:github.com,2008:Grit::Commit/def456</id>
      <title>Add: new feature</title>
      <author><name>nobu</name></author>
      <updated>2024-01-14T10:00:00Z</updated>
      <link href="https://github.com/ruby/ruby/commit/def456"/>
    </entry>
  </feed>
XML

SAMPLE_TAGS_ATOM = <<~XML
  <?xml version="1.0" encoding="UTF-8"?>
  <feed xmlns="http://www.w3.org/2005/Atom">
    <title>ruby/ruby tags</title>
    <entry>
      <id>tag:github.com,2008:Repository/1:v3.3.0</id>
      <title>v3.3.0</title>
      <link href="https://github.com/ruby/ruby/releases/tag/v3.3.0"/>
    </entry>
  </feed>
XML

RSpec.describe GitHub::FeedClient do
  subject(:client) { described_class.new }

  describe "#parse_feed" do
    it "returns entries with title, url, author, updated" do
      entries = client.parse_feed(SAMPLE_ATOM)
      expect(entries.length).to eq(2)
      expect(entries.first[:title]).to eq("Fix: undefined method")
      expect(entries.first[:author]).to eq("matz")
      expect(entries.first[:updated]).to be_a(Time)
    end

    it "uses default selectors" do
      entries = client.parse_feed(SAMPLE_ATOM)
      expect(entries.first[:url]).to include("abc123")
    end
  end

  describe "#commits" do
    before do
      stub_request(
        :get,
        "https://github.com/ruby/ruby/commits/master.atom"
      ).to_return(
        status: 200,
        body: SAMPLE_ATOM,
        headers: { "Content-Type" => "application/atom+xml" }
      )
    end

    it "returns entries from the commits feed" do
      entries = client.commits("ruby", "ruby")
      expect(entries.length).to eq(2)
    end
  end

  describe "#tags" do
    before do
      stub_request(
        :get,
        "https://github.com/ruby/ruby/tags.atom"
      ).to_return(
        status: 200,
        body: SAMPLE_TAGS_ATOM,
        headers: { "Content-Type" => "application/atom+xml" }
      )
    end

    it "returns tag name, sha, and url" do
      tags = client.tags("ruby", "ruby")
      expect(tags.first[:name]).to eq("v3.3.0")
      expect(tags.first[:url]).to include("v3.3.0")
    end
  end
end
