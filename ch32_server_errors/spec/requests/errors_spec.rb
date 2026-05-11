# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Error handling", type: :request do
  describe "404 Not Found" do
    it "returns 404 JSON for missing repository" do
      get "/repositories/99999"
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:error)
    end

    it "returns 404 JSON for missing user" do
      get "/users/99999"
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:error]).to be_a(String)
    end
  end

  describe "400 Bad Request" do
    it "returns error JSON for invalid params" do
      # Send empty body — create action will fail with validation error
      post "/users",
           params: { user: { login: "" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:error)
      expect(response.status).to be >= 400
    end
  end

  describe "500 Internal Server Error" do
    it "returns 500 JSON for unhandled exceptions" do
      get "/boom"
      expect(response).to have_http_status(:internal_server_error)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:error]).to eq("Internal server error")
    end

    it "does not leak exception details" do
      get "/boom"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:error]).not_to include("Boom!")
    end
  end
end
