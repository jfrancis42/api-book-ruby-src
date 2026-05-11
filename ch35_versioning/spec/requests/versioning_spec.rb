# frozen_string_literal: true

require "rails_helper"

RSpec.describe "API Versioning", type: :request do
  describe "GET /v1/repositories" do
    before { get "/v1/repositories" }

    it "returns 200" do
      expect(response).to have_http_status(:ok)
    end

    it "returns id and name fields" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body.first.keys).to include(:id, :name)
    end

    it "does not include full_name" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body.first.keys).not_to include(:full_name)
    end

    it "includes Deprecation header" do
      expect(response.headers["Deprecation"]).to eq("true")
    end

    it "includes Sunset header" do
      expect(response.headers["Sunset"]).to be_present
    end
  end

  describe "GET /v2/repositories" do
    before { get "/v2/repositories" }

    it "returns 200" do
      expect(response).to have_http_status(:ok)
    end

    it "includes full_name field" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body.first).to have_key(:full_name)
    end

    it "full_name includes slash" do
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body.first[:full_name]).to include("/")
    end
  end
end
