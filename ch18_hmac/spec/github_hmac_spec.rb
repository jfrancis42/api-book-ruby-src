# frozen_string_literal: true

require "json"
require_relative "../lib/github_hmac"

RSpec.describe GitHub::WebhookVerifier do
  let(:secret) { "super_secret" }
  subject(:verifier) { described_class.new(secret: secret) }

  let(:payload) { '{"action":"push","ref":"refs/heads/main"}' }

  describe "#signature_for" do
    it "returns sha256= prefix" do
      sig = verifier.signature_for(payload)
      expect(sig).to start_with("sha256=")
    end

    it "is deterministic" do
      expect(verifier.signature_for(payload))
        .to eq(verifier.signature_for(payload))
    end

    it "produces a 64-char hex after prefix" do
      sig = verifier.signature_for(payload)
      hex = sig.sub("sha256=", "")
      expect(hex.length).to eq(64)
      expect(hex).to match(/\A[0-9a-f]+\z/)
    end
  end

  describe "#valid?" do
    context "with correct signature" do
      it "returns true" do
        sig = verifier.signature_for(payload)
        expect(verifier.valid?(payload, sig)).to be true
      end
    end

    context "with incorrect signature" do
      it "returns false" do
        expect(
          verifier.valid?(payload, "sha256=aaabbbccc")
        ).to be false
      end
    end

    context "with nil signature" do
      it "returns false" do
        expect(verifier.valid?(payload, nil)).to be false
      end
    end
  end

  describe "#verify!" do
    it "raises SignatureError on mismatch" do
      expect {
        verifier.verify!(payload, "sha256=wrong")
      }.to raise_error(GitHub::SignatureError)
    end

    it "raises SignatureError on nil" do
      expect {
        verifier.verify!(payload, nil)
      }.to raise_error(GitHub::SignatureError,
        /Missing/)
    end

    it "returns true on match" do
      sig = verifier.signature_for(payload)
      expect(verifier.verify!(payload, sig)).to be true
    end
  end
end

RSpec.describe GitHub::WebhookParser do
  let(:secret) { "super_secret" }
  subject(:parser) { described_class.new(secret: secret) }
  let(:verifier) do
    GitHub::WebhookVerifier.new(secret: secret)
  end

  describe "#parse push event" do
    let(:body) do
      JSON.generate(
        ref: "refs/heads/main",
        pusher: { name: "matz" }
      )
    end

    it "returns a PushEvent" do
      sig = verifier.signature_for(body)
      result = parser.parse(body, {
        "X-Hub-Signature-256" => sig,
        "X-GitHub-Event"      => "push"
      })
      expect(result).to be_a(GitHub::WebhookParser::PushEvent)
      expect(result.ref).to eq("refs/heads/main")
      expect(result.pusher).to eq("matz")
    end
  end

  describe "#parse issues event" do
    let(:body) do
      JSON.generate(
        action: "opened",
        issue: { number: 42, title: "Bug report" }
      )
    end

    it "returns an IssueEvent" do
      sig = verifier.signature_for(body)
      result = parser.parse(body, {
        "X-Hub-Signature-256" => sig,
        "X-GitHub-Event"      => "issues"
      })
      expect(result).to be_a(
        GitHub::WebhookParser::IssueEvent
      )
      expect(result.action).to eq("opened")
    end
  end
end
