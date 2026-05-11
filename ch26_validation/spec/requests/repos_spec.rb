# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Repositories (validation)", type: :request do
  before(:each) { Repository.clear! }

  describe "POST /repositories with valid params" do
    let(:valid_attrs) do
      { repository: { name: "my-project", description: "A great project" } }
    end

    it "returns 201" do
      post "/repositories",
           params: valid_attrs.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:created)
    end

    it "stores and returns the repository" do
      post "/repositories",
           params: valid_attrs.to_json,
           headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data][:name]).to eq("my-project")
    end
  end

  describe "POST /repositories with blank name" do
    it "returns 422" do
      post "/repositories",
           params: { repository: { name: "" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns validation errors in details" do
      post "/repositories",
           params: { repository: { name: "" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:details][:name]).to be_an(Array)
    end
  end

  describe "POST /repositories with name too long" do
    it "returns 422 with length error" do
      post "/repositories",
           params: { repository: { name: "a" * 101 } }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "POST /repositories with reserved name" do
    it "returns 422 for 'admin'" do
      post "/repositories",
           params: { repository: { name: "admin" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unprocessable_entity)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:details][:name].first).to include("reserved")
    end
  end

  describe "POST /repositories with invalid format" do
    it "returns 422 for name with spaces" do
      post "/repositories",
           params: { repository: { name: "my project" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /repositories" do
    before do
      Repository.new(name: "rails", stars: 100).save
      Repository.new(name: "devise", stars: 50).save
    end

    it "returns stored repositories" do
      get "/repositories"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data].length).to eq(2)
    end

    it "includes meta total" do
      get "/repositories"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:meta][:total]).to eq(2)
    end
  end

  describe "GET /repositories/:id" do
    before { Repository.new(id: 10, name: "rails", stars: 100).save }

    it "returns the repository" do
      get "/repositories/10"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data][:name]).to eq("rails")
    end

    it "returns 404 for missing repo" do
      get "/repositories/9999"
      expect(response).to have_http_status(:not_found)
    end
  end
end
