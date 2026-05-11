# frozen_string_literal: true

require "rails_helper"

RSpec.describe "V1::Auth", type: :request do
  let!(:user) { create(:user, login: "octocat", password: "secret123") }

  describe "POST /v1/auth/login" do
    context "with valid credentials" do
      it "returns 200 OK with a token" do
        post_json "/v1/auth/login", { login: "octocat", password: "secret123" }
        expect(response).to have_http_status(:ok)
        expect(json_body[:token]).to be_present
      end

      it "returns user info" do
        post_json "/v1/auth/login", { login: "octocat", password: "secret123" }
        expect(json_body[:user][:login]).to eq("octocat")
      end
    end

    context "with invalid credentials" do
      it "returns 401 for wrong password" do
        post_json "/v1/auth/login", { login: "octocat", password: "wrong" }
        expect(response).to have_http_status(:unauthorized)
        expect(json_body[:error]).to be_present
      end

      it "returns 401 for unknown user" do
        post_json "/v1/auth/login", { login: "nobody", password: "secret123" }
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe "GET /v1/auth/me" do
    it "returns current user when authenticated" do
      hdrs = login_as(user, password: "secret123")
      get "/v1/auth/me", headers: hdrs
      expect(response).to have_http_status(:ok)
      expect(json_body[:user][:login]).to eq("octocat")
    end

    it "returns 401 without token" do
      get "/v1/auth/me"
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns 401 with invalid token" do
      get "/v1/auth/me", headers: { "Authorization" => "Bearer bogus.token.here" }
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
