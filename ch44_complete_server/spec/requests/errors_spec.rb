# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Error handling", type: :request do
  let!(:user) { create(:user) }
  let(:hdrs)  { login_as(user) }

  describe "404 Not Found" do
    it "returns 404 JSON for missing repository" do
      get "/v1/repositories/99999", headers: hdrs
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:error)
    end

    it "returns 404 JSON for missing user" do
      get "/v1/users/99999", headers: hdrs
      expect(response).to have_http_status(:not_found)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:error]).to be_a(String)
    end
  end

  describe "401 Unauthorized" do
    it "returns 401 without auth header" do
      get "/v1/repositories"
      expect(response).to have_http_status(:unauthorized)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:error)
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
