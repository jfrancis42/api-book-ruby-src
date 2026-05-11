# frozen_string_literal: true

require "faraday"

module GitHub
  class Error < StandardError
    attr_reader :status
    def initialize(msg, status: nil)
      super(msg)
      @status = status
    end
  end
  class NotFoundError < Error; end

  class Client
    BASE_URL = "https://api.github.com"

    def initialize(token:)
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["Authorization"] = "Bearer #{token}"
        f.headers["Accept"]        = "application/json"
        f.headers["User-Agent"]    = "ruby-on-the-wire/1.0"
      end
    end

    def user(login)
      resp = @conn.get("/users/#{login}")
      raise NotFoundError.new("Not found", status: 404) \
        if resp.status == 404
      resp.body
    end

    def repos(login, per_page: 30)
      @conn.get("/users/#{login}/repos",
        per_page: per_page).body
    end

    def zen
      @conn.get("/zen").body
    end
  end
end
