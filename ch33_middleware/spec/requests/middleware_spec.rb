# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Middleware", type: :request do
  describe "RequestId middleware" do
    it "adds X-Request-Id header to all responses" do
      get "/health"
      expect(response.headers["X-Request-Id"]).to be_present
    end

    it "uses provided X-Request-Id if sent" do
      get "/health", headers: { "X-Request-Id" => "my-custom-id" }
      expect(response.headers["X-Request-Id"]).to eq("my-custom-id")
    end

    it "generates a UUID when none provided" do
      get "/health"
      uuid = response.headers["X-Request-Id"]
      expect(uuid).to match(
        /\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/
      )
    end
  end

  describe "ApiLogger middleware" do
    it "writes [API] tag to the log" do
      # Clear log file and make a request
      log_file = Rails.root.join("log/test.log")
      File.write(log_file, "")
      get "/health"
      log_content = File.read(log_file)
      expect(log_content).to include("[API] GET /health")
    end
  end
end
