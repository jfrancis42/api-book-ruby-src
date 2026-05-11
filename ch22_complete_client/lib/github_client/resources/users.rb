# frozen_string_literal: true

module GitHubClient
  module Resources
    class Users
      def initialize(conn:)
        @conn = conn
      end

      def get(login)
        @conn.get("/users/#{login}").body
      end

      def me
        @conn.get("/user").body
      end

      def repos(login, per_page: 30)
        @conn.get(
          "/users/#{login}/repos",
          per_page: per_page
        ).body
      end
    end
  end
end
