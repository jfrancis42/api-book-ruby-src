# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::Client do
  subject(:client) { described_class.new }
  let(:base) { "https://api.github.com" }

  describe "#user" do
    context "when user exists" do
      before do
        stub_request(:get, "#{base}/users/matz")
          .to_return(
            status: 200,
            body: JSON.generate(login: "matz", name: "Matz"),
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "returns the user hash" do
        expect(client.user("matz")[:login]).to eq("matz")
      end
    end

    context "when user not found (404)" do
      before do
        stub_request(:get, "#{base}/users/nobody")
          .to_return(
            status: 404,
            body: JSON.generate(message: "Not Found"),
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "raises NotFoundError" do
        expect {
          client.user("nobody")
        }.to raise_error(GitHub::NotFoundError)
      end

      it "includes the status code" do
        client.user("nobody")
      rescue GitHub::NotFoundError => e
        expect(e.status).to eq(404)
      end
    end

    context "when unauthorized (401)" do
      before do
        stub_request(:get, "#{base}/users/matz")
          .to_return(
            status: 401,
            body: JSON.generate(message: "Bad credentials"),
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "raises UnauthorizedError" do
        expect {
          client.user("matz")
        }.to raise_error(GitHub::UnauthorizedError)
      end
    end

    context "when rate limited (429)" do
      before do
        stub_request(:get, "#{base}/users/matz")
          .to_return(
            status: 429,
            body: JSON.generate(
              message: "rate limit exceeded"
            ),
            headers: {
              "Content-Type" => "application/json",
              "Retry-After"  => "60"
            }
          )
      end

      it "raises RateLimitError" do
        expect {
          client.user("matz")
        }.to raise_error(GitHub::RateLimitError)
      end
    end

    context "when server error (500)" do
      before do
        stub_request(:get, "#{base}/users/matz")
          .to_return(
            status: 500,
            body: JSON.generate(
              message: "Internal Server Error"
            ),
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "raises ServerError" do
        expect {
          client.user("matz")
        }.to raise_error(GitHub::ServerError)
      end
    end

    context "when connection fails" do
      before do
        stub_request(:get, "#{base}/users/matz")
          .to_raise(Faraday::ConnectionFailed.new("ECONNREFUSED"))
      end

      it "raises ConnectionError" do
        expect {
          client.user("matz")
        }.to raise_error(GitHub::ConnectionError)
      end
    end
  end

  describe GitHub::UnprocessableError do
    it "returns errors array from response_body" do
      error = described_class.new(
        "Unprocessable",
        status: 422,
        response_body: {
          message: "Validation Failed",
          errors: [
            { field: "name", message: "already exists" }
          ]
        }
      )
      expect(error.errors.first[:field]).to eq("name")
    end

    it "returns empty array when no errors key" do
      error = described_class.new("Err", response_body: {})
      expect(error.errors).to eq([])
    end
  end
end
