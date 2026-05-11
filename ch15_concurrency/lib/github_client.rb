# frozen_string_literal: true

require "faraday"
require "concurrent"

module GitHub
  class ParallelClient
    BASE_URL = "https://api.github.com"

    attr_reader :last_error_count

    def initialize(token: nil)
      @last_error_count = 0
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["Accept"]     = "application/json"
        f.headers["User-Agent"] = "ruby-on-the-wire/1.0"
        if token
          f.headers["Authorization"] = "Bearer #{token}"
        end
      end
    end

    def fetch_all(paths)
      @last_error_count = 0
      threads = paths.map do |path|
        Thread.new do
          begin
            @conn.get(path).body
          rescue Faraday::Error => e
            { error: e.message }
          end
        end
      end
      results = threads.map(&:value)
      @last_error_count = results.count { |r|
        r.is_a?(Hash) && r.key?(:error)
      }
      results
    end

    def users(logins)
      paths = logins.map { |l| "/users/#{l}" }
      results = fetch_all(paths)
      logins.zip(results).to_h
    end

    def repos_for_users(logins)
      paths = logins.map { |l| "/users/#{l}/repos" }
      results = fetch_all(paths)
      logins.zip(results).each_with_object({}) do |
        (login, repos), h
      |
        h[login] = Array(repos)
      end
    end
  end
end
