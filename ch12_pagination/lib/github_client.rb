# frozen_string_literal: true

require "faraday"

module GitHub
  class PaginatedClient
    BASE_URL = "https://api.github.com"

    def initialize(token: nil)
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

    def get_all(path, params = {})
      results = []
      url     = nil

      loop do
        resp = if url
          @conn.get(url)
        else
          @conn.get(path, params.merge(per_page: 100))
        end

        results.concat(Array(resp.body))

        links = parse_links(resp.headers["link"])
        break unless links[:next]
        url = links[:next]
      end

      results
    end

    def count_all_pages(path, **params)
      total = 0
      url   = nil

      loop do
        resp = if url
          @conn.get(url)
        else
          @conn.get(path, params.merge(per_page: 100))
        end

        total += Array(resp.body).length

        links = parse_links(resp.headers["link"])
        break unless links[:next]
        url = links[:next]
      end

      total
    end

    def each_page(path, params = {})
      return enum_for(:each_page, path, params) \
        unless block_given?

      url = nil
      loop do
        resp = if url
          @conn.get(url)
        else
          @conn.get(path, params.merge(per_page: 30))
        end

        yield resp.body

        links = parse_links(resp.headers["link"])
        break unless links[:next]
        url = links[:next]
      end
    end

    def issues(owner, repo, **params)
      Enumerator::Lazy.new(Float::INFINITY) do |yielder|
        each_page(
          "/repos/#{owner}/#{repo}/issues", params
        ) do |page|
          page.each { |issue| yielder << issue }
        end
      end
    end

    def parse_links(header)
      return {} unless header
      header.scan(/<([^>]+)>;\s*rel="([^"]+)"/)
            .each_with_object({}) do |(url, rel), h|
              h[rel.to_sym] = url
            end
    end
  end
end
