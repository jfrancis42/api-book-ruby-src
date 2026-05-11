# frozen_string_literal: true

require "faraday"

module GitHub
  class Error < StandardError
    attr_reader :status, :response_body

    def initialize(
      message,
      status: nil,
      response_body: nil
    )
      super(message)
      @status        = status
      @response_body = response_body
    end
  end

  class NotFoundError      < Error; end
  class UnauthorizedError  < Error; end
  class ForbiddenError     < Error; end

  class UnprocessableError < Error
    def errors
      return [] unless response_body.is_a?(Hash)
      Array(response_body[:errors])
    end
  end

  class RateLimitError     < Error; end
  class ServerError        < Error; end
  class ConnectionError    < Error; end

  class Client
    BASE_URL = "https://api.github.com"

    def initialize(token: nil)
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.response :raise_error
        f.headers["Accept"]     = "application/json"
        f.headers["User-Agent"] = "ruby-on-the-wire/1.0"
        if token
          f.headers["Authorization"] = "Bearer #{token}"
        end
      end
    end

    def user(login)
      with_error_handling { @conn.get("/users/#{login}").body }
    end

    def repo(owner, name)
      with_error_handling do
        @conn.get("/repos/#{owner}/#{name}").body
      end
    end

    private

    def with_error_handling
      yield
    rescue Faraday::ResourceNotFound => e
      raise GitHub::NotFoundError.new(
        extract_message(e), status: 404,
        response_body: parse_body(e)
      )
    rescue Faraday::UnauthorizedError => e
      raise GitHub::UnauthorizedError.new(
        extract_message(e), status: 401,
        response_body: parse_body(e)
      )
    rescue Faraday::ForbiddenError => e
      raise GitHub::ForbiddenError.new(
        extract_message(e), status: 403,
        response_body: parse_body(e)
      )
    rescue Faraday::UnprocessableEntityError => e
      raise GitHub::UnprocessableError.new(
        extract_message(e), status: 422,
        response_body: parse_body(e)
      )
    rescue Faraday::TooManyRequestsError => e
      raise GitHub::RateLimitError.new(
        extract_message(e), status: 429,
        response_body: parse_body(e)
      )
    rescue Faraday::ServerError => e
      raise GitHub::ServerError.new(
        extract_message(e),
        status: e.response_status,
        response_body: parse_body(e)
      )
    rescue Faraday::ConnectionFailed => e
      raise GitHub::ConnectionError,
        "Network error: #{e.message}"
    end

    def extract_message(faraday_error)
      body = parse_body(faraday_error)
      body.is_a?(Hash) ? (body[:message] || "Error") : "Error"
    rescue StandardError
      "Error"
    end

    def parse_body(faraday_error)
      return nil unless faraday_error.respond_to?(:response)
      resp = faraday_error.response
      return nil unless resp
      body = resp[:body]
      return body if body.is_a?(Hash)
      JSON.parse(body.to_s, symbolize_names: true)
    rescue JSON::ParserError
      nil
    end
  end
end
