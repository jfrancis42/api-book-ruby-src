# frozen_string_literal: true

require "rails_helper"

RSpec.describe "PATCH endpoints", type: :request do
  describe "PATCH /repositories/:id" do
    let!(:repo) { create(:repository, name: "old-name", description: "old desc", stars: 10) }

    it "returns 200 on success" do
      patch "/repositories/#{repo.id}",
            params: { repository: { name: "new-name" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:ok)
    end

    it "updates only the given field" do
      patch "/repositories/#{repo.id}",
            params: { repository: { name: "new-name" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:name]).to eq("new-name")
      expect(body[:description]).to eq("old desc")
    end

    it "leaves other fields unchanged" do
      patch "/repositories/#{repo.id}",
            params: { repository: { description: "new desc" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:name]).to eq("old-name")
    end

    it "returns 404 for missing repo" do
      patch "/repositories/99999",
            params: { repository: { name: "x" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:not_found)
    end

    it "returns 422 for invalid name" do
      patch "/repositories/#{repo.id}",
            params: { repository: { name: "bad name" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /users/:id" do
    let!(:user) { create(:user, login: "oldlogin", email: "old@test.com") }

    it "updates login" do
      patch "/users/#{user.id}",
            params: { user: { login: "newlogin" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:login]).to eq("newlogin")
    end

    it "returns 422 for duplicate login" do
      create(:user, login: "taken")
      patch "/users/#{user.id}",
            params: { user: { login: "taken" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
