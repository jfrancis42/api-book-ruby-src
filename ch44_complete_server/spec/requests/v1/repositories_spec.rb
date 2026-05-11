# frozen_string_literal: true

require "rails_helper"

RSpec.describe "V1::Repositories", type: :request do
  let!(:user) { create(:user) }
  let(:hdrs)  { login_as(user) }

  describe "GET /v1/repositories" do
    before { create_list(:repository, 3, owner: user) }

    it "returns 200 with paginated data" do
      get "/v1/repositories", headers: hdrs
      expect(response).to have_http_status(:ok)
      body = json_body
      expect(body[:data]).to be_an(Array)
      expect(body[:meta][:total]).to eq(3)
    end

    it "includes full_name in each repository" do
      get "/v1/repositories", headers: hdrs
      json_body[:data].each do |r|
        expect(r[:full_name]).to include("/")
      end
    end

    it "requires authentication" do
      get "/v1/repositories"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /v1/repositories/:id" do
    let!(:repo) { create(:repository, owner: user, name: "my-repo") }

    it "returns repository data" do
      get "/v1/repositories/#{repo.id}", headers: hdrs
      expect(response).to have_http_status(:ok)
      expect(json_body[:data][:name]).to eq("my-repo")
    end

    it "returns 404 for missing repo" do
      get "/v1/repositories/99999", headers: hdrs
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /v1/repositories" do
    it "creates a repository and returns 201" do
      post_json "/v1/repositories",
                { repository: { name: "new-repo", description: "Fresh" } },
                headers: hdrs
      expect(response).to have_http_status(:created)
      expect(json_body[:data][:name]).to eq("new-repo")
    end

    it "sets Location header" do
      post_json "/v1/repositories",
                { repository: { name: "new-repo" } },
                headers: hdrs
      expect(response.headers["Location"]).to be_present
    end

    it "returns 422 for invalid name" do
      post_json "/v1/repositories",
                { repository: { name: "invalid name" } },
                headers: hdrs
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /v1/repositories/:id" do
    let!(:repo) { create(:repository, owner: user, name: "old-name") }

    it "updates the repository" do
      patch_json "/v1/repositories/#{repo.id}",
                 { repository: { description: "Updated desc" } },
                 headers: hdrs
      expect(response).to have_http_status(:ok)
      expect(json_body[:data][:description]).to eq("Updated desc")
    end
  end

  describe "DELETE /v1/repositories/:id" do
    let!(:repo) { create(:repository, owner: user) }

    it "deletes the repository and returns 204" do
      delete "/v1/repositories/#{repo.id}", headers: hdrs
      expect(response).to have_http_status(:no_content)
    end

    it "removes the repository from the database" do
      expect {
        delete "/v1/repositories/#{repo.id}", headers: hdrs
      }.to change(Repository, :count).by(-1)
    end
  end
end
