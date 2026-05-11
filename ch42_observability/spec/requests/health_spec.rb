# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Health endpoint", type: :request do
  describe "GET /health" do
    before { create(:repository, owner: create(:user)) }

    it "returns 200 OK when everything is healthy" do
      get "/health"
      expect(response).to have_http_status(:ok)
    end

    it "reports healthy status" do
      get "/health"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:status]).to eq("healthy")
    end

    it "includes database check" do
      get "/health"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:checks][:database]).to be true
    end

    it "includes cache check" do
      get "/health"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:checks][:cache]).to be true
    end

    it "includes repositories_count as non-negative integer" do
      get "/health"
      body = JSON.parse(response.body, symbolize_names: true)
      count = body[:checks][:repositories_count]
      expect(count).to be_a(Integer)
      expect(count).to be >= 0
    end

    it "includes rails version" do
      get "/health"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:version]).to eq(Rails.version)
    end

    it "includes ISO 8601 timestamp" do
      get "/health"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:time]).to match(/\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/)
    end
  end
end
