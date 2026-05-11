# frozen_string_literal: true

require "faraday"

module GitHub
  class RateLimitInfo
    attr_reader :limit, :remaining, :used, :reset_at,
                :search_remaining, :search_reset_at

    def initialize(data)
      core   = data.dig(:rate, :resources, :core) ||
               data[:rate] || {}
      search = data.dig(:rate, :resources, :search) || {}

      @limit            = core[:limit]
      @remaining        = core[:remaining]
      @used             = core[:used]
      @reset_at         = core[:reset] ?
        Time.at(core[:reset].to_i) : nil
      @search_remaining = search[:remaining]
      @search_reset_at  = search[:reset] ?
        Time.at(search[:reset].to_i) : nil
    end

    def low?(threshold: 100)
      remaining.to_i < threshold
    end

    def wait_seconds
      return 0 unless reset_at
      [reset_at - Time.now, 0].max.ceil
    end
  end

  class RateLimitClient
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

    def rate_limit
      resp = @conn.get("/rate_limit")
      RateLimitInfo.new(resp.body)
    end

    def remaining
      resp = @conn.get("/rate_limit")
      resp.body.dig(:rate, :resources, :core, :remaining)
    end
  end

  class ThrottledClient
    BASE_URL   = "https://api.github.com"
    PAUSE_THRESHOLD = 50

    def initialize(token:)
      @remaining   = nil
      @reset_at    = nil
      @hits        = 0
      @misses      = 0
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["Authorization"] = "Bearer #{token}"
        f.headers["Accept"]        = "application/json"
        f.headers["User-Agent"]    = "ruby-on-the-wire/1.0"
      end
    end

    def get(path, params = {})
      maybe_pause
      resp = @conn.get(path, params)
      update_rate_info(resp)
      track_cache(resp)
      resp.body
    end

    def rate_limit_summary
      {
        remaining: @remaining,
        limit:     nil,
        resets_in: @reset_at ? [(@reset_at - Time.now).ceil, 0].max : nil
      }
    end

    def cache_stats
      { hits: @hits, misses: @misses }
    end

    private

    def update_rate_info(resp)
      @remaining = resp.headers["x-ratelimit-remaining"]&.to_i
      reset_ts   = resp.headers["x-ratelimit-reset"]&.to_i
      @reset_at  = reset_ts ? Time.at(reset_ts) : nil
    end

    def track_cache(resp)
      if resp.status == 304
        @hits += 1
      else
        @misses += 1
      end
    end

    def maybe_pause
      return unless @remaining && @reset_at
      return unless @remaining < PAUSE_THRESHOLD
      wait = (@reset_at - Time.now).ceil
      return unless wait > 0
      sleep(wait)
    end
  end
end
