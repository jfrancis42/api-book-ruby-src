# frozen_string_literal: true

require "faraday"

module GitHub
  class ConfigurationError < StandardError; end

  class AuthenticatedClient
    BASE_URL = "https://api.github.com"

    def self.from_env
      token = ENV["GITHUB_TOKEN"]
      if token.nil? || token.empty?
        raise ConfigurationError,
          "GITHUB_TOKEN environment variable is not set"
      end
      new(token: token)
    end

    def initialize(token:)
      if token.to_s.empty?
        raise ArgumentError, "token required"
      end

      @token = token
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["Authorization"] = "Bearer #{token}"
        f.headers["Accept"]        = "application/json"
        f.headers["User-Agent"]    = "ruby-on-the-wire/1.0"
      end
    end

    def me
      @conn.get("/user").body
    end

    def my_repos
      @conn.get("/user/repos").body
    end

    def initialized_with_token?
      true
    end

    def valid?
      resp = @conn.get("/user")
      resp.status == 200
    end

    def scopes
      resp = @conn.get("/user")
      header = resp.headers["x-oauth-scopes"].to_s
      header.split(", ").map(&:strip).reject(&:empty?)
    end
  end
end
