# frozen_string_literal: true

require "rails_helper"

RSpec.describe "V1::Issues", type: :request do
  let!(:user) { create(:user) }
  let!(:repo) { create(:repository, owner: user) }
  let(:hdrs)  { login_as(user) }

  describe "GET /v1/repositories/:repository_id/issues" do
    before { create_list(:issue, 3, repository: repo, author: user) }

    it "returns 200 with issues" do
      get "/v1/repositories/#{repo.id}/issues", headers: hdrs
      expect(response).to have_http_status(:ok)
      expect(json_body[:data].length).to eq(3)
    end

    it "filters by state" do
      create(:issue, repository: repo, author: user, state: "closed")
      get "/v1/repositories/#{repo.id}/issues",
          params:  { state: "open" },
          headers: hdrs
      json_body[:data].each { |i| expect(i[:state]).to eq("open") }
    end
  end

  describe "POST /v1/repositories/:repository_id/issues" do
    it "creates an issue and returns 201" do
      post_json "/v1/repositories/#{repo.id}/issues",
                { issue: { title: "Bug found", body: "It breaks" } },
                headers: hdrs
      expect(response).to have_http_status(:created)
      expect(json_body[:data][:title]).to eq("Bug found")
    end

    it "sets the current user as author" do
      post_json "/v1/repositories/#{repo.id}/issues",
                { issue: { title: "My Issue" } },
                headers: hdrs
      expect(json_body[:data][:author]).to eq(user.login)
    end

    it "returns 422 for missing title" do
      post_json "/v1/repositories/#{repo.id}/issues",
                { issue: { body: "No title" } },
                headers: hdrs
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /v1/repositories/:repository_id/issues/:id" do
    let!(:issue) { create(:issue, repository: repo, author: user, state: "open") }

    it "closes an issue" do
      patch_json "/v1/repositories/#{repo.id}/issues/#{issue.id}",
                 { issue: { state: "closed" } },
                 headers: hdrs
      expect(response).to have_http_status(:ok)
      expect(json_body[:data][:state]).to eq("closed")
    end
  end

  describe "DELETE /v1/repositories/:repository_id/issues/:id" do
    let!(:issue) { create(:issue, repository: repo, author: user) }

    it "deletes the issue and returns 204" do
      delete "/v1/repositories/#{repo.id}/issues/#{issue.id}", headers: hdrs
      expect(response).to have_http_status(:no_content)
    end
  end

  describe "End-to-end lifecycle" do
    it "supports the full issue lifecycle" do
      # Create
      post_json "/v1/repositories/#{repo.id}/issues",
                { issue: { title: "Feature request", body: "Add dark mode" } },
                headers: hdrs
      expect(response).to have_http_status(:created)
      issue_id = json_body[:data][:id]

      # Read
      get "/v1/repositories/#{repo.id}/issues/#{issue_id}", headers: hdrs
      expect(json_body[:data][:title]).to eq("Feature request")

      # Update
      patch_json "/v1/repositories/#{repo.id}/issues/#{issue_id}",
                 { issue: { state: "closed" } },
                 headers: hdrs
      expect(json_body[:data][:state]).to eq("closed")

      # Delete
      delete "/v1/repositories/#{repo.id}/issues/#{issue_id}", headers: hdrs
      expect(response).to have_http_status(:no_content)
    end
  end
end
