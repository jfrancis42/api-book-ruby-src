# frozen_string_literal: true

require_relative "github_client/version"
require_relative "github_client/errors"
require_relative "github_client/connection"
require_relative "github_client/resources/users"
require_relative "github_client/resources/repos"
require_relative "github_client/resources/issues"
require_relative "github_client/resources/search"
require_relative "github_client/resources/rate_limit"

module GitHubClient
  def self.new(token: ENV["GITHUB_TOKEN"], **opts)
    conn = Connection.new(token: token, **opts)
    Client.new(connection: conn)
  end

  class Client
    attr_reader :users, :repos, :issues,
                :search, :rate_limit

    def initialize(connection:)
      @users      = Resources::Users.new(
        conn: connection)
      @repos      = Resources::Repos.new(
        conn: connection)
      @issues     = Resources::Issues.new(
        conn: connection)
      @search     = Resources::Search.new(
        conn: connection)
      @rate_limit = Resources::RateLimit.new(
        conn: connection)
    end
  end
end
