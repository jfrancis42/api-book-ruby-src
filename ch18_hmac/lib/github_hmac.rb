# frozen_string_literal: true

require "openssl"

module GitHub
  class SignatureError < StandardError; end

  class WebhookVerifier
    def initialize(secret:)
      @secret = secret
    end

    def signature_for(payload)
      "sha256=" + OpenSSL::HMAC.hexdigest(
        "sha256", @secret, payload
      )
    end

    def verify!(payload, signature_header)
      unless signature_header
        raise SignatureError,
          "Missing X-Hub-Signature-256"
      end

      expected = signature_for(payload)

      unless OpenSSL.secure_compare(
        signature_header, expected
      )
        raise SignatureError,
          "Signature mismatch"
      end

      true
    end

    def valid?(payload, signature_header)
      verify!(payload, signature_header)
      true
    rescue SignatureError
      false
    end
  end

  class WebhookParser
    PushEvent = Struct.new(:ref, :pusher, keyword_init: true)
    PrEvent   = Struct.new(:action, :pr, keyword_init: true)
    IssueEvent = Struct.new(:action, :issue, keyword_init: true)

    def initialize(secret:)
      @verifier = WebhookVerifier.new(secret: secret)
    end

    def parse(body, headers)
      sig   = headers["HTTP_X_HUB_SIGNATURE_256"] ||
              headers["X-Hub-Signature-256"]
      event = headers["HTTP_X_GITHUB_EVENT"] ||
              headers["X-GitHub-Event"]

      @verifier.verify!(body, sig)

      payload = JSON.parse(body, symbolize_names: true)
      build_event(event, payload)
    end

    private

    def build_event(event, payload)
      case event
      when "push"
        PushEvent.new(
          ref:    payload[:ref],
          pusher: payload.dig(:pusher, :name)
        )
      when "pull_request"
        PrEvent.new(
          action: payload[:action],
          pr:     payload[:pull_request]
        )
      when "issues"
        IssueEvent.new(
          action: payload[:action],
          issue:  payload[:issue]
        )
      else
        payload
      end
    end
  end
end
