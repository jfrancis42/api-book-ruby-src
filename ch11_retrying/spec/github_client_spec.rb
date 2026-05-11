# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::RetryClient do
  subject(:client) { described_class.new }
  let(:base) { "https://api.github.com" }

  describe "#get" do
    context "when first two requests timeout, third succeeds" do
      before do
        stub_request(:get, "#{base}/users/matz")
          .to_raise(Faraday::TimeoutError).then
          .to_raise(Faraday::TimeoutError).then
          .to_return(
            status: 200,
            body: JSON.generate(login: "matz"),
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "returns the successful response after retries" do
        result = client.get("/users/matz")
        expect(result[:login]).to eq("matz")
      end
    end

    context "when all retries fail" do
      before do
        stub_request(:get, "#{base}/users/matz")
          .to_raise(Faraday::ConnectionFailed.new("ECONNREFUSED"))
      end

      it "raises after exhausting retries" do
        expect {
          client.get("/users/matz")
        }.to raise_error(Faraday::ConnectionFailed)
      end
    end
  end
end

RSpec.describe GitHub::ResilienceClient do
  subject(:client) { described_class.new }
  let(:base) { "https://api.github.com" }

  describe "circuit breaker" do
    it "starts in closed state" do
      expect(client.circuit_state).to eq(:closed)
    end

    context "after threshold failures" do
      before do
        stub_request(:get, "#{base}/fail")
          .to_raise(Faraday::ConnectionFailed.new("err"))
      end

      it "opens the circuit after 5 failures" do
        5.times do
          begin; client.get("/fail"); rescue; end
        end
        expect(client.circuit_state).to eq(:open)
      end

      it "raises CircuitOpenError when open" do
        5.times do
          begin; client.get("/fail"); rescue; end
        end
        expect {
          client.get("/fail")
        }.to raise_error(GitHub::CircuitOpenError)
      end
    end

    context "when circuit is closed and request succeeds" do
      before do
        stub_request(:get, "#{base}/users/matz")
          .to_return(
            status: 200,
            body: JSON.generate(login: "matz"),
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "remains closed" do
        client.get("/users/matz")
        expect(client.circuit_state).to eq(:closed)
      end
    end
  end
end
