# frozen_string_literal: true

module GitHubClient
  module Resources
    class RateLimit
      def initialize(conn:)
        @conn = conn
      end

      def get
        @conn.get("/rate_limit").body
      end

      def remaining
        get.dig(:rate, :resources, :core, :remaining)
      end
    end
  end
end
