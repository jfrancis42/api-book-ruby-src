# frozen_string_literal: true

require "faraday"

module GitHub
  VERSION = "1.0.0"

  class Connection
    BASE_URL     = "https://api.github.com"
    TIMEOUT      = 15
    OPEN_TIMEOUT = 5

    attr_reader :timeout

    def initialize(
      token:,
      timeout:      TIMEOUT,
      open_timeout: OPEN_TIMEOUT,
      ssl_verify:   true,
      user_agent:   "ruby-on-the-wire/#{GitHub::VERSION}"
    )
      @timeout = timeout
      @faraday = Faraday.new(
        url: BASE_URL,
        headers: {
          "Accept"        => "application/json",
          "Authorization" => "Bearer #{token}",
          "User-Agent"    => user_agent
        },
        ssl:     { verify: ssl_verify },
        request: {
          timeout:      timeout,
          open_timeout: open_timeout
        }
      ) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
      end
    end

    def get(path, params = {})
      @faraday.get(path, params)
    end

    def post(path, body = nil)
      @faraday.post(path, body)
    end

    def patch(path, body = nil)
      @faraday.patch(path, body)
    end

    def put(path, body = nil)
      @faraday.put(path, body)
    end

    def delete(path)
      @faraday.delete(path)
    end
  end

  module ClientBase
    def initialize(connection:)
      @connection = connection
    end

    private

    def get(path, params = {})
      @connection.get(path, params).body
    end

    def post(path, body)
      @connection.post(path, body).body
    end

    def patch(path, body)
      @connection.patch(path, body).body
    end

    def delete(path)
      resp = @connection.delete(path)
      resp.status == 204
    end
  end

  class Users
    include ClientBase

    def get_user(login)
      get("/users/#{login}")
    end

    def my_profile
      get("/user")
    end
  end

  class Repos
    include ClientBase

    def list(login, per_page: 30)
      get("/users/#{login}/repos", per_page: per_page)
    end

    def create(name:, **opts)
      post("/user/repos", opts.merge(name: name))
    end

    def delete_repo(owner, name)
      delete("/repos/#{owner}/#{name}")
    end
  end

  class Client
    attr_reader :users, :repos

    def initialize(token:, **opts)
      conn = Connection.new(token: token, **opts)
      @users = Users.new(connection: conn)
      @repos = Repos.new(connection: conn)
    end
  end
end
