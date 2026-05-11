# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Users", type: :request do
  let!(:user) { create(:user, login: "octocat", email: "octocat@github.com") }

  describe "GET /users" do
    it "returns 200 OK" do
      get "/users"
      expect(response).to have_http_status(:ok)
    end

    it "returns array of users" do
      get "/users"
      expect(json_body).to be_an(Array)
      expect(json_body.first[:login]).to eq("octocat")
    end
  end

  describe "GET /users/:id" do
    it "returns user data" do
      get "/users/#{user.id}"
      expect(response).to have_http_status(:ok)
      expect(json_body[:login]).to eq("octocat")
      expect(json_body[:email]).to eq("octocat@github.com")
    end

    it "returns 404 for missing user" do
      get "/users/99999"
      expect(response).to have_http_status(:not_found)
      expect(json_body).to have_key(:error)
    end
  end

  describe "POST /users" do
    it "creates a user and returns 201" do
      post_json "/users", { user: { login: "newuser", email: "new@example.com" } }
      expect(response).to have_http_status(:created)
    end

    it "returns the created user" do
      post_json "/users", { user: { login: "newuser", email: "new@example.com" } }
      expect(json_body[:login]).to eq("newuser")
    end

    it "sets Location header" do
      post_json "/users", { user: { login: "newuser", email: "new@example.com" } }
      expect(response.headers["Location"]).to be_present
    end

    it "returns 422 for duplicate login" do
      post_json "/users", { user: { login: "octocat", email: "other@example.com" } }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_body).to have_key(:error)
    end

    it "returns 422 for missing email" do
      post_json "/users", { user: { login: "someone" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
