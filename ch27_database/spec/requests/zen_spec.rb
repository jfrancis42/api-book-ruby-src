# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Zen", type: :request do
  describe "GET /zen" do
    before { get "/zen" }

    it "returns 200" do
      expect(response).to have_http_status(:ok)
    end

    it "returns a quote" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:quote]).to be_a(String)
      expect(body[:quote]).not_to be_empty
    end

    it "returns a known quote" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(ZenController::QUOTES).to include(body[:quote])
    end

    it "returns JSON content type" do
      expect(response.content_type).to include("application/json")
    end
  end
end
