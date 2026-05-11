# frozen_string_literal: true

module GitHubClient
  module Resources
    class Search
      def initialize(conn:)
        @conn = conn
      end

      def repos(query, sort: "stars", per_page: 10)
        @conn.get("/search/repositories",
          q: query, sort: sort,
          per_page: per_page).body
      end

      def users(query, per_page: 10)
        @conn.get("/search/users",
          q: query, per_page: per_page).body
      end

      def issues(query, state: "open", per_page: 10)
        @conn.get("/search/issues",
          q: "#{query} state:#{state}",
          per_page: per_page).body
      end
    end
  end
end
