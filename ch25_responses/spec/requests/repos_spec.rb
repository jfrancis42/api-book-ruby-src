# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Repositories (responses)", type: :request do
  describe "GET /repositories" do
    before { get "/repositories" }

    it "returns 200" do
      expect(response).to have_http_status(:ok)
    end

    it "wraps response in data key" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:data)
    end

    it "includes meta total" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:meta][:total]).to eq(3)
    end

    it "includes html_url in each item" do
      body = JSON.parse(response.body, symbolize_names: true)
      body[:data].each do |repo|
        expect(repo[:html_url]).to start_with("https://github.com/")
      end
    end
  end

  describe "GET /repositories/:id" do
    it "wraps single resource in data key" do
      get "/repositories/1"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:data)
      expect(body[:data][:name]).to eq("rails")
    end

    it "returns html_url from serializer" do
      get "/repositories/1"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data][:html_url]).to eq("https://github.com/rails")
    end

    it "returns 404 with error key for missing repo" do
      get "/repositories/9999"
      body = JSON.parse(response.body, symbolize_names: true)
      expect(response).to have_http_status(:not_found)
      expect(body).to have_key(:error)
    end
  end

  describe "POST /repositories" do
    it "returns 201 with data wrapper" do
      post "/repositories",
           params: { repository: { name: "new-repo" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body).to have_key(:data)
    end

    it "includes html_url for new repo" do
      post "/repositories",
           params: { repository: { name: "new-repo" } }.to_json,
           headers: { "Content-Type" => "application/json" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data][:html_url]).to eq("https://github.com/new-repo")
    end
  end

  describe "PATCH /repositories/:id" do
    it "returns updated resource in data wrapper" do
      patch "/repositories/1",
            params: { repository: { name: "updated-rails" } }.to_json,
            headers: { "Content-Type" => "application/json" }
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:data][:name]).to eq("updated-rails")
    end
  end

  describe "DELETE /repositories/:id" do
    it "returns 204 with no body" do
      delete "/repositories/1"
      expect(response).to have_http_status(:no_content)
      expect(response.body).to be_empty
    end
  end

  describe "RepositorySerializer" do
    subject { RepositorySerializer.new(id: 1, name: "myrepo", stars: 42) }

    it "includes html_url" do
      expect(subject.as_json[:html_url]).to eq("https://github.com/myrepo")
    end

    it "includes stars" do
      expect(subject.as_json[:stars]).to eq(42)
    end
  end
end
