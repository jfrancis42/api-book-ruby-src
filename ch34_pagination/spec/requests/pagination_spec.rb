# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Pagination", type: :request do
  let(:owner) { create(:user) }

  before do
    12.times { |i| create(:repository, owner: owner, name: "repo-#{i}") }
  end

  describe "GET /repositories?page=1&per_page=5" do
    it "returns first 5 repositories" do
      get "/repositories?page=1"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data].length).to eq(5)
    end

    it "returns total_count of 12" do
      get "/repositories?page=1"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:meta][:total_count]).to eq(12)
    end

    it "returns total_pages of 3" do
      get "/repositories?page=1"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:meta][:total_pages]).to eq(3)
    end

    it "includes a Link header" do
      get "/repositories?page=1"
      expect(response.headers["Link"]).to be_present
    end

    it "Link header includes rel=next on page 1" do
      get "/repositories?page=1"
      expect(response.headers["Link"]).to include('rel="next"')
    end
  end

  describe "GET /repositories?page=2" do
    it "returns 5 results on page 2" do
      get "/repositories?page=2"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data].length).to eq(5)
    end

    it "includes rel=prev on page 2" do
      get "/repositories?page=2"
      expect(response.headers["Link"]).to include('rel="prev"')
    end
  end

  describe "GET /repositories?page=3" do
    it "returns 2 results on last page" do
      get "/repositories?page=3"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data].length).to eq(2)
    end

    it "does not include rel=next on last page" do
      get "/repositories?page=3"
      expect(response.headers["Link"]).not_to include('rel="next"')
    end
  end
end
