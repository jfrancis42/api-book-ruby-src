# frozen_string_literal: true

require "faraday"

module GitHub
  class CreateError < StandardError; end

  class RepoCreator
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

    def create_repo(
      name:,
      description: "",
      private: false,
      auto_init: false
    )
      resp = @conn.post("/user/repos", {
        name:        name,
        description: description,
        private:     private,
        auto_init:   auto_init
      })
      raise CreateError, build_error(resp) \
        unless resp.status == 201
      resp.body
    end

    def create_issue(
      owner:, repo:, title:, body: nil, labels: []
    )
      payload = { title: title }
      payload[:body]   = body   if body
      payload[:labels] = labels unless labels.empty?
      resp = @conn.post(
        "/repos/#{owner}/#{repo}/issues", payload
      )
      raise CreateError, build_error(resp) \
        unless resp.status == 201
      resp.body
    end

    def fork_repo(owner:, repo:)
      resp = @conn.post(
        "/repos/#{owner}/#{repo}/forks", {}
      )
      raise CreateError, build_error(resp) \
        unless resp.status == 202
      resp.body
    end

    def create_release(
      owner:, repo:, tag_name:,
      name: nil, body: nil, draft: false
    )
      payload = { tag_name: tag_name, draft: draft }
      payload[:name] = name if name
      payload[:body] = body if body
      resp = @conn.post(
        "/repos/#{owner}/#{repo}/releases", payload
      )
      raise CreateError, build_error(resp) \
        unless resp.status == 201
      resp.body
    end

    private

    def build_error(resp)
      msg = resp.body.is_a?(Hash) ?
        resp.body[:message] : resp.body.to_s
      "GitHub API error (#{resp.status}): #{msg}"
    end
  end

  class GistClient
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

    def create(description:, files:, public: true)
      api_files = files.transform_values do |content|
        { content: content }
      end
      resp = @conn.post("/gists", {
        description: description,
        public:      public,
        files:       api_files
      })
      raise CreateError, "Gist creation failed" \
        unless resp.status == 201
      resp.body
    end
  end
end
