# frozen_string_literal: true

require "rack/test"
require "json"
require_relative "../lib/webhook_receiver"

RSpec.describe GitHub::WebhookReceiver do
  include Rack::Test::Methods

  let(:secret) { "test_secret" }
  let(:app)    { described_class.new(secret: secret) }

  def sign_payload(payload)
    "sha256=" + OpenSSL::HMAC.hexdigest(
      "sha256", secret, payload
    )
  end

  describe "POST with valid push event" do
    let(:payload) do
      JSON.generate(
        ref: "refs/heads/main",
        pusher: { name: "matz" }
      )
    end

    it "returns 200" do
      post "/",
           payload,
           "CONTENT_TYPE"             => "application/json",
           "HTTP_X_HUB_SIGNATURE_256" => sign_payload(payload),
           "HTTP_X_GITHUB_EVENT"      => "push"
      expect(last_response.status).to eq(200)
    end

    it "returns ok: true body" do
      post "/",
           payload,
           "CONTENT_TYPE"             => "application/json",
           "HTTP_X_HUB_SIGNATURE_256" => sign_payload(payload),
           "HTTP_X_GITHUB_EVENT"      => "push"
      body = JSON.parse(last_response.body,
        symbolize_names: true)
      expect(body[:ok]).to be true
    end
  end

  describe "POST with invalid signature" do
    it "returns 403" do
      post "/",
           '{"test": true}',
           "HTTP_X_HUB_SIGNATURE_256" => "sha256=invalid",
           "HTTP_X_GITHUB_EVENT"      => "push"
      expect(last_response.status).to eq(403)
    end
  end

  describe "POST with missing signature" do
    it "returns 403" do
      post "/",
           '{"test": true}',
           "HTTP_X_GITHUB_EVENT" => "push"
      expect(last_response.status).to eq(403)
    end
  end

  describe "GET request" do
    it "returns 405" do
      get "/"
      expect(last_response.status).to eq(405)
    end
  end

  describe "POST create event" do
    let(:payload) do
      JSON.generate(
        ref_type: "branch",
        ref: "feature/new"
      )
    end

    it "returns 200" do
      post "/",
           payload,
           "CONTENT_TYPE"             => "application/json",
           "HTTP_X_HUB_SIGNATURE_256" => sign_payload(payload),
           "HTTP_X_GITHUB_EVENT"      => "create"
      expect(last_response.status).to eq(200)
    end
  end
end

RSpec.describe GitHub::WebhookRouter do
  include Rack::Test::Methods

  let(:secret) { "router_secret" }
  subject(:router) { described_class.new(secret: secret) }
  let(:app) { router }

  def sign_payload(payload)
    "sha256=" + OpenSSL::HMAC.hexdigest(
      "sha256", secret, payload
    )
  end

  describe "routing to registered handler" do
    it "calls the push handler" do
      received_payload = nil
      router.on("push") { |p| received_payload = p }

      payload = JSON.generate(ref: "refs/heads/main")
      post "/",
           payload,
           "CONTENT_TYPE"             => "application/json",
           "HTTP_X_HUB_SIGNATURE_256" => sign_payload(payload),
           "HTTP_X_GITHUB_EVENT"      => "push"

      expect(last_response.status).to eq(200)
      expect(received_payload[:ref]).to eq("refs/heads/main")
    end
  end

  describe "unregistered event" do
    it "returns 200 with ignored message" do
      payload = JSON.generate(action: "something")
      post "/",
           payload,
           "CONTENT_TYPE"             => "application/json",
           "HTTP_X_HUB_SIGNATURE_256" => sign_payload(payload),
           "HTTP_X_GITHUB_EVENT"      => "unknown_event"

      expect(last_response.status).to eq(200)
      body = JSON.parse(last_response.body,
        symbolize_names: true)
      expect(body[:message]).to eq("event ignored")
    end
  end
end
