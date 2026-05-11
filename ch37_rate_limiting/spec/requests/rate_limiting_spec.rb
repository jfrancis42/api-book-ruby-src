# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Rate Limiting", type: :request do
  before do
    Rack::Attack.enabled = true
    Rack::Attack.reset!
  end

  after do
    Rack::Attack.reset!
  end

  describe "throttling" do
    it "allows requests under the limit" do
      3.times { get "/health" }
      expect(response).to have_http_status(:ok)
    end

    it "returns 429 after exceeding 5 requests in 10 seconds" do
      6.times { get "/health" }
      expect(response).to have_http_status(:too_many_requests)
    end

    it "returns Retry-After header when throttled" do
      6.times { get "/health" }
      expect(response.headers["Retry-After"]).to be_present
    end

    it "returns error JSON when throttled" do
      6.times { get "/health" }
      body = JSON.parse(response.body, symbolize_names: true)
      expect(body[:error]).to include("Rate limit")
    end
  end

  describe "allowlisted requests" do
    it "bypasses throttle for X-Internal: true requests" do
      10.times do
        get "/health", headers: { "X-Internal" => "true" }
      end
      expect(response).to have_http_status(:ok)
    end
  end
end
