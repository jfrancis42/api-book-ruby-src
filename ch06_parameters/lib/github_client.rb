# frozen_string_literal: true

require "faraday"

module GitHub
  class RepoClient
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

    def repos(
      login,
      type: "public",
      sort: "updated",
      per_page: 30,
      page: 1
    )
      @conn.get(
        "/users/#{login}/repos",
        type: type, sort: sort,
        per_page: per_page, page: page
      ).body
    end

    def search_repos(
      query,
      sort: "stars",
      order: "desc",
      per_page: 10
    )
      @conn.get(
        "/search/repositories",
        q: query, sort: sort,
        order: order, per_page: per_page
      ).body
    end

    def issues(
      owner, repo,
      state: "open",
      labels: nil,
      per_page: 30
    )
      params = { state: state, per_page: per_page }
      params[:labels] = labels if labels
      @conn.get(
        "/repos/#{owner}/#{repo}/issues", params
      ).body
    end

    def commits(
      owner, repo,
      since: nil,
      until_date: nil,
      per_page: 30
    )
      params = { per_page: per_page }
      params[:since] = since        if since
      params[:until] = until_date   if until_date
      @conn.get(
        "/repos/#{owner}/#{repo}/commits", params
      ).body
    end

    def starred_by(login, per_page: 10)
      resp = @conn.get(
        "/users/#{login}/starred",
        per_page: per_page
      )
      resp.body.map { |r| r[:full_name] }
    end
  end

  class SearchClient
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

    def code(query, language: nil, user: nil)
      parts = [query]
      parts << "language:#{language}" if language
      parts << "user:#{user}"         if user
      full_query = parts.join(" ")
      @conn.get(
        "/search/code", q: full_query
      ).body
    end
  end
end
