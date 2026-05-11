# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Health", type: :request do
  describe "GET /health" do
    before { get "/health" }

    it "returns 200" do
      expect(response).to have_http_status(:ok)
    end

    it "returns status ok" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:status]).to eq("ok")
    end

    it "returns a timestamp" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:timestamp]).to match(/\d{4}-\d{2}-\d{2}T/)
    end

    it "returns rails version" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:version]).to eq(Rails.version)
    end

    it "returns JSON content type" do
      expect(response.content_type).to include("application/json")
    end
  end
end
