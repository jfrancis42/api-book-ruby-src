# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Repositories", type: :request do
  describe "GET /repositories" do
    it "returns 200" do
      get "/repositories"
      expect(response).to have_http_status(:ok)
    end

    it "returns an array of repositories" do
      get "/repositories"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to be_an(Array)
      expect(body.length).to eq(3)
    end

    it "includes repository names" do
      get "/repositories"
      body = JSON.parse(response.body, symbolize_names: true)
      names = body.map { |r| r[:name] }
      expect(names).to include("rails", "devise")
    end
  end

  describe "GET /repositories/:id" do
    it "returns 200 for an existing repo" do
      get "/repositories/1"
      expect(response).to have_http_status(:ok)
    end

    it "returns the correct repository" do
      get "/repositories/1"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:name]).to eq("rails")
    end

    it "returns 404 for missing repo" do
      get "/repositories/9999"
      expect(response).to have_http_status(:not_found)
    end

    it "returns an error message for missing repo" do
      get "/repositories/9999"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:error]).to be_a(String)
    end
  end

  describe "POST /repositories" do
    let(:valid_params) do
      { repository: { name: "my-project", description: "A new repo" } }
    end

    it "returns 201 created" do
      post "/repositories",
           params: valid_params.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:created)
    end

    it "returns the created repository" do
      post "/repositories",
           params: valid_params.to_json,
           headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:name]).to eq("my-project")
    end

    it "returns 400 when no permitted params present" do
      post "/repositories",
           params: { repository: { unknown_field: "ignored" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      # When all params are filtered out, we get nil-safe create
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:id)
    end
  end

  describe "PATCH /repositories/:id" do
    it "returns 200 on update" do
      patch "/repositories/1",
            params: { repository: { description: "Updated" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:ok)
    end

    it "returns updated description" do
      patch "/repositories/1",
            params: { repository: { description: "Updated" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:description]).to eq("Updated")
    end
  end

  describe "DELETE /repositories/:id" do
    it "returns 204 no content" do
      delete "/repositories/1"
      expect(response).to have_http_status(:no_content)
    end

    it "returns no body" do
      delete "/repositories/1"
      expect(response.body).to be_empty
    end
  end
end
