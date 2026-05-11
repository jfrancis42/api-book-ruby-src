# frozen_string_literal: true

require "faraday"
require "faraday/retry"

module GitHub
  class RateLimitError  < StandardError; end
  class ServerError     < StandardError; end
  class ConnectionError < StandardError; end
  class CircuitOpenError < StandardError; end

  class RetryClient
    BASE_URL = "https://api.github.com"

    def initialize(token: nil, max_retries: 3)
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.request :retry, {
          max:             max_retries,
          interval:        0.1,
          backoff_factor:  2,
          retry_statuses:  [429, 503],
          exceptions: [
            Faraday::TimeoutError,
            Faraday::ConnectionFailed,
            Faraday::ServerError
          ]
        }
        f.headers["Accept"]     = "application/json"
        f.headers["User-Agent"] = "ruby-on-the-wire/1.0"
        if token
          f.headers["Authorization"] = "Bearer #{token}"
        end
      end
    end

    def get(path, params = {})
      @conn.get(path, params).body
    end
  end

  class ResilienceClient
    FAILURE_THRESHOLD = 5
    HALF_OPEN_TIMEOUT = 60

    def initialize(token: nil)
      @conn = Faraday.new(url: "https://api.github.com") do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["User-Agent"] = "ruby-on-the-wire/1.0"
        if token
          f.headers["Authorization"] = "Bearer #{token}"
        end
      end
      @failures    = 0
      @state       = :closed
      @opened_at   = nil
    end

    def get(path)
      check_circuit!
      begin
        resp = @conn.get(path)
        on_success
        resp.body
      rescue Faraday::Error
        on_failure
        raise
      end
    end

    def circuit_state
      @state
    end

    private

    def check_circuit!
      return if @state == :closed

      if @state == :open
        elapsed = Time.now - (@opened_at || Time.now)
        if elapsed >= HALF_OPEN_TIMEOUT
          @state = :half_open
        else
          raise CircuitOpenError,
            "Circuit is open, not making request"
        end
      end
    end

    def on_success
      @failures  = 0
      @state     = :closed
      @opened_at = nil
    end

    def on_failure
      @failures += 1
      if @failures >= FAILURE_THRESHOLD
        @state     = :open
        @opened_at = Time.now
      end
    end
  end
end
