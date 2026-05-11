# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Authentication", type: :request do
  let(:user) { create(:user, password: "secret123") }

  describe "POST /auth/login" do
    it "returns a token with valid credentials" do
      post "/auth/login",
           params: { login: user.login, password: "secret123" }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:token]).to be_a(String)
      expect(body[:token].split(".").length).to eq(3)
    end

    it "returns 401 with wrong password" do
      post "/auth/login",
           params: { login: user.login, password: "wrong" }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns expires_in" do
      post "/auth/login",
           params: { login: user.login, password: "secret123" }.to_json,
           headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:expires_in]).to be_a(Integer)
    end
  end

  describe "Authenticated requests" do
    let(:token) { TokenService.encode(user_id: user.id) }
    let(:auth_headers) { { "Authorization" => "Bearer #{token}" } }

    it "returns 200 with valid token" do
      get "/auth/me", headers: auth_headers
      expect(response).to have_http_status(:ok)
    end

    it "returns user login" do
      get "/auth/me", headers: auth_headers
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:login]).to eq(user.login)
    end

    it "returns 401 without token" do
      get "/auth/me"
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 401 with invalid token" do
      get "/auth/me", headers: { "Authorization" => "Bearer invalid.token.here" }
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 401 with expired token" do
      expired_payload = { user_id: user.id, exp: 1.hour.ago.to_i }
      expired_token   = JWT.encode(expired_payload, TokenService::SECRET, "HS256")
      get "/auth/me", headers: { "Authorization" => "Bearer #{expired_token}" }
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
