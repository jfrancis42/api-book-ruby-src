# frozen_string_literal: true

require "faraday"
require "json"

module GitHub
  class ZenClient
    BASE_URL = "https://api.github.com"

    attr_reader :last_status

    def initialize
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.headers["Accept"]     = "application/json"
        f.headers["User-Agent"] = "ruby-on-the-wire/1.0"
      end
      @last_status = nil
    end

    def zen
      response = @conn.get("/zen")
      @last_status = response.status
      response.body
    end

    def user_info(login)
      response = @conn.get("/users/#{login}")
      @last_status = response.status
      JSON.parse(response.body, symbolize_names: true)
    end

    def status
      @last_status
    end
  end
end
