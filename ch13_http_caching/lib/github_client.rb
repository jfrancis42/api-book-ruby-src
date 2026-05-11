# frozen_string_literal: true

require "faraday"

module GitHub
  class CacheEntry
    attr_reader :body, :etag, :expires_at

    def initialize(body:, etag: nil, max_age: 0)
      @body       = body
      @etag       = etag
      @expires_at = Time.now + max_age.to_i
    end

    def fresh?
      Time.now < @expires_at
    end
  end

  class CachingClient
    BASE_URL = "https://api.github.com"

    def initialize(token: nil)
      @cache = {}
      @hits  = 0
      @misses = 0
      @conn  = Faraday.new(url: BASE_URL) do |f|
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

    def get(path, params = {})
      cache_key = build_cache_key(path, params)
      entry     = @cache[cache_key]

      if entry&.fresh?
        @hits += 1
        return entry.body
      end

      headers = {}
      headers["If-None-Match"] = entry.etag if entry&.etag

      resp = @conn.get(path, params) do |req|
        headers.each { |k, v| req.headers[k] = v }
      end

      if resp.status == 304
        @hits += 1
        return entry.body
      end

      @misses += 1

      max_age = parse_max_age(
        resp.headers["cache-control"]
      )
      @cache[cache_key] = CacheEntry.new(
        body:    resp.body,
        etag:    resp.headers["etag"],
        max_age: max_age
      )

      resp.body
    end

    def cache_stats
      { hits: @hits, misses: @misses }
    end

    private

    def build_cache_key(path, params)
      return path if params.empty?
      sorted = params.sort.map { |k, v| "#{k}=#{v}" }
      "#{path}?#{sorted.join('&')}"
    end

    def parse_max_age(header)
      return 0 unless header
      match = header.match(/max-age=(\d+)/)
      match ? match[1].to_i : 0
    end
  end
end
