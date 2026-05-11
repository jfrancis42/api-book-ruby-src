# frozen_string_literal: true

require "faraday"
require "faraday/retry"

module GitHubClient
  class Connection
    BASE_URL     = "https://api.github.com"
    TIMEOUT      = 15
    OPEN_TIMEOUT = 5

    def initialize(
      token:,
      timeout:      TIMEOUT,
      open_timeout: OPEN_TIMEOUT
    )
      raise ArgumentError, "token is required" \
        if token.to_s.empty?

      @faraday = Faraday.new(
        url: BASE_URL,
        request: {
          timeout:      timeout,
          open_timeout: open_timeout
        }
      ) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.request :retry, {
          max:            2,
          interval:       0.2,
          backoff_factor: 2,
          retry_statuses: [429, 503],
          exceptions:     [
            Faraday::TimeoutError,
            Faraday::ConnectionFailed
          ]
        }
        f.headers["Authorization"] = "Bearer #{token}"
        f.headers["Accept"]        = "application/json"
        f.headers["User-Agent"]    =
          "ruby-github-client/#{GitHubClient::VERSION}"
      end
    end

    def get(path, params = {}, &block)
      with_errors { @faraday.get(path, params, &block) }
    end

    def post(path, body = nil)
      with_errors { @faraday.post(path, body) }
    end

    def patch(path, body = nil)
      with_errors { @faraday.patch(path, body) }
    end

    def put(path, body = nil)
      with_errors { @faraday.put(path, body) }
    end

    def delete(path)
      with_errors { @faraday.delete(path) }
    end

    private

    def with_errors
      yield
    rescue Faraday::ResourceNotFound
      raise GitHubClient::NotFoundError, "Not found"
    rescue Faraday::UnauthorizedError
      raise GitHubClient::AuthError, "Unauthorized"
    rescue Faraday::TooManyRequestsError
      raise GitHubClient::RateLimitError,
        "Rate limit exceeded"
    rescue Faraday::ServerError => e
      raise GitHubClient::ServerError, e.message
    rescue Faraday::ConnectionFailed => e
      raise GitHubClient::NetworkError, e.message
    end
  end
end
