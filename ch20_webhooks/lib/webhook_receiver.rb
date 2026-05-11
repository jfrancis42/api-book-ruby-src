# frozen_string_literal: true

require "rack"
require "json"
require "openssl"

module GitHub
  class WebhookReceiver
    def initialize(secret:)
      @secret = secret
    end

    def call(env)
      request = Rack::Request.new(env)
      return method_not_allowed unless request.post?

      body      = request.body.read
      signature = env["HTTP_X_HUB_SIGNATURE_256"]
      event     = env["HTTP_X_GITHUB_EVENT"]
      delivery  = env["HTTP_X_GITHUB_DELIVERY"]

      unless valid_signature?(body, signature)
        return forbidden("Invalid signature")
      end

      payload = JSON.parse(body, symbolize_names: true)
      log_event(event, delivery)
      handle_event(event, payload)

      [200, { "Content-Type" => "application/json" },
       [JSON.generate({ ok: true })]]
    end

    private

    def valid_signature?(body, signature)
      return false unless signature
      expected = "sha256=" + OpenSSL::HMAC.hexdigest(
        "sha256", @secret, body
      )
      OpenSSL.secure_compare(signature, expected)
    end

    def log_event(event, delivery)
      $stdout.puts "Event: #{event} (#{delivery})"
    end

    def handle_event(event, payload)
      case event
      when "push"           then handle_push(payload)
      when "pull_request"   then handle_pull_request(payload)
      when "issues"         then handle_issue(payload)
      when "create"         then handle_create(payload)
      end
    end

    def handle_push(payload)
      branch = payload[:ref]&.sub("refs/heads/", "")
      pusher = payload.dig(:pusher, :name)
      $stdout.puts "Push to #{branch} by #{pusher}"
    end

    def handle_pull_request(payload)
      action = payload[:action]
      title  = payload.dig(:pull_request, :title)
      $stdout.puts "PR #{action}: #{title}"
    end

    def handle_issue(payload)
      action = payload[:action]
      title  = payload.dig(:issue, :title)
      $stdout.puts "Issue #{action}: #{title}"
    end

    def handle_create(payload)
      ref_type = payload[:ref_type]
      ref      = payload[:ref]
      $stdout.puts "Created #{ref_type}: #{ref}"
    end

    def method_not_allowed
      [405, { "Content-Type" => "text/plain" },
       ["Method Not Allowed"]]
    end

    def forbidden(message)
      [403, { "Content-Type" => "text/plain" },
       [message]]
    end
  end

  class WebhookRouter
    def initialize(secret:)
      @secret   = secret
      @handlers = {}
      @verifier = WebhookVerifier.new(secret: secret)
    end

    def on(event_type, &block)
      @handlers[event_type] = block
    end

    def call(env)
      request = Rack::Request.new(env)
      body      = request.body.read
      signature = env["HTTP_X_HUB_SIGNATURE_256"]
      event     = env["HTTP_X_GITHUB_EVENT"]

      unless valid_signature?(body, signature)
        return [403, { "Content-Type" => "text/plain" },
                ["Invalid signature"]]
      end

      payload = JSON.parse(body, symbolize_names: true)

      handler = @handlers[event]
      if handler
        handler.call(payload)
        [200, { "Content-Type" => "application/json" },
         [JSON.generate({ ok: true, event: event })]]
      else
        [200, { "Content-Type" => "application/json" },
         [JSON.generate({
           ok: true, message: "event ignored"
         })]]
      end
    end

    private

    def valid_signature?(body, signature)
      return false unless signature
      expected = "sha256=" + OpenSSL::HMAC.hexdigest(
        "sha256", @secret, body
      )
      OpenSSL.secure_compare(signature, expected)
    end
  end

  # Alias for backward compatibility
  class WebhookVerifier
    def initialize(secret:)
      @secret = secret
    end
  end
end
