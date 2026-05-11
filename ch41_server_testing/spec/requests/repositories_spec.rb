# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Repositories", type: :request do
  let(:owner) { create(:user) }
  let!(:repo)  { create(:repository, owner: owner, name: "myrepo", stars: 10) }

  describe "GET /repositories" do
    it "returns 200 OK" do
      get "/repositories"
      expect(response).to have_http_status(:ok)
    end

    it "returns all repositories" do
      get "/repositories"
      expect(json_body.length).to eq(1)
    end

    it "filters by search query" do
      create(:repository, owner: create(:user), name: "another", description: "unrelated")
      get "/repositories", params: { q: "myrepo" }
      expect(json_body.map { |r| r[:name] }).to include("myrepo")
      expect(json_body.map { |r| r[:name] }).not_to include("another")
    end

    it "filters public repos" do
      create(:repository, owner: create(:user), name: "secret", private: true)
      get "/repositories", params: { public: "true" }
      json_body.each { |r| expect(r[:private]).to be false }
    end

    it "sorts by stars descending" do
      create(:repository, owner: create(:user), name: "popular", stars: 999)
      get "/repositories", params: { sort: "stars" }
      stars = json_body.map { |r| r[:stars] }
      expect(stars).to eq(stars.sort.reverse)
    end
  end

  describe "GET /repositories/:id" do
    it "returns 200 with repository data" do
      get "/repositories/#{repo.id}"
      expect(response).to have_http_status(:ok)
      expect(json_body[:name]).to eq("myrepo")
    end

    it "includes owner login" do
      get "/repositories/#{repo.id}"
      expect(json_body[:owner]).to eq(owner.login)
    end

    it "returns 404 for missing repository" do
      get "/repositories/99999"
      expect(response).to have_http_status(:not_found)
      expect(json_body).to have_key(:error)
    end
  end

  describe "POST /repositories" do
    let(:valid_params) do
      { repository: { name: "new-repo", description: "Created", owner_id: owner.id } }
    end

    it "creates a repository and returns 201" do
      post_json "/repositories", valid_params
      expect(response).to have_http_status(:created)
    end

    it "returns the new repository data" do
      post_json "/repositories", valid_params
      expect(json_body[:name]).to eq("new-repo")
    end

    it "sets Location header" do
      post_json "/repositories", valid_params
      expect(response.headers["Location"]).to be_present
    end

    it "returns 422 for invalid name" do
      post_json "/repositories",
                { repository: { name: "invalid name", description: "bad", owner_id: owner.id } }
      expect(response).to have_http_status(:unprocessable_entity)
      expect(json_body).to have_key(:error)
    end
  end
end
