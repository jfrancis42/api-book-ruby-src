# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Repositories (queries)", type: :request do
  let(:owner) { create(:user) }

  before do
    create(:repository, owner: owner, name: "rails",    stars: 500,
           description: "Web framework", private: false)
    create(:repository, owner: create(:user), name: "devise",  stars: 200,
           description: "Auth gem", private: false)
    create(:repository, owner: create(:user), name: "sidekiq", stars: 100,
           description: "Background jobs", private: true)
  end

  describe "GET /repositories" do
    it "returns all repositories" do
      get "/repositories"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body.length).to eq(3)
    end
  end

  describe "GET /repositories?q=rails" do
    it "returns only matching repositories" do
      get "/repositories?q=rails"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body.length).to eq(1)
      expect(body.first[:name]).to eq("rails")
    end
  end

  describe "GET /repositories?public=true" do
    it "returns only public repositories" do
      get "/repositories?public=true"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body.all? { |r| !r[:private] }).to be true
    end
  end

  describe "GET /repositories?sort=stars" do
    it "returns repositories ordered by stars descending" do
      get "/repositories?sort=stars"
      body = JSON.parse(response.body, symbolize_names: true)
      stars = body.map { |r| r[:stars] }
      expect(stars).to eq(stars.sort.reverse)
    end
  end

  describe "GET /repositories/:id" do
    it "returns repository with owner" do
      repo = Repository.first
      get "/repositories/#{repo.id}"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:owner)
    end
  end
end
