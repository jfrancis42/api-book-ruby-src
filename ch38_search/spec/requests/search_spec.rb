# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Search", type: :request do
  let(:owner) { create(:user) }

  before do
    create(:repository, owner: owner, name: "rails-api",
           description: "Web framework", stars: 500)
    create(:repository, owner: create(:user), name: "sinatra",
           description: "Minimal web app", stars: 100)
    create(:repository, owner: create(:user), name: "devise",
           description: "Auth for rails", stars: 300)
  end

  describe "GET /search/repositories?q=rails" do
    it "returns matching repositories" do
      get "/search/repositories?q=rails"
      body = JSON.parse(response.body, symbolize_names: true)
      names = body[:data].map { |r| r[:name] }
      expect(names).to include("rails-api")
    end

    it "returns matches in description too" do
      get "/search/repositories?q=rails"
      body = JSON.parse(response.body, symbolize_names: true)
      names = body[:data].map { |r| r[:name] }
      expect(names).to include("devise")  # 'rails' in description
    end

    it "does not return non-matching repos" do
      get "/search/repositories?q=rails"
      body = JSON.parse(response.body, symbolize_names: true)
      names = body[:data].map { |r| r[:name] }
      expect(names).not_to include("sinatra")
    end

    it "returns meta with total and query" do
      get "/search/repositories?q=rails"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:meta][:query]).to eq("rails")
      expect(body[:meta][:total]).to be_a(Integer)
    end

    it "returns 400 when q param is missing" do
      get "/search/repositories"
      expect(response).to have_http_status(:bad_request)
    end
  end
end
