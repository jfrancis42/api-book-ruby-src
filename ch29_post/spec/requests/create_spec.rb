# frozen_string_literal: true

require "rails_helper"

RSpec.describe "POST endpoints", type: :request do
  describe "POST /users" do
    let(:valid_params) do
      { user: { login: "newuser", email: "new@example.com" } }
    end

    it "returns 201 created" do
      post "/users",
           params: valid_params.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:created)
    end

    it "creates the user" do
      expect {
        post "/users",
             params: valid_params.to_json,
             headers: { "Content-Type" => "application/json" }
      }.to change(User, :count).by(1)
    end

    it "returns a Location header" do
      post "/users",
           params: valid_params.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response.headers["Location"]).to match(%r{/users/\d+})
    end

    it "returns the user data" do
      post "/users",
           params: valid_params.to_json,
           headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:login]).to eq("newuser")
    end

    it "returns 422 for missing login" do
      post "/users",
           params: { user: { email: "test@test.com" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "POST /repositories" do
    let!(:owner) { create(:user) }
    let(:valid_params) do
      { repository: { name: "my-project", description: "Cool",
                      owner_id: owner.id } }
    end

    it "returns 201 created" do
      post "/repositories",
           params: valid_params.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:created)
    end

    it "creates the repository" do
      expect {
        post "/repositories",
             params: valid_params.to_json,
             headers: { "Content-Type" => "application/json" }
      }.to change(Repository, :count).by(1)
    end

    it "returns a Location header" do
      post "/repositories",
           params: valid_params.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response.headers["Location"]).to match(%r{/repositories/\d+})
    end

    it "returns 422 for blank name" do
      post "/repositories",
           params: { repository: { name: "", owner_id: owner.id } }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns validation details on failure" do
      post "/repositories",
           params: { repository: { name: "", owner_id: owner.id } }.to_json,
           headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:details]).to have_key(:name)
    end
  end
end
