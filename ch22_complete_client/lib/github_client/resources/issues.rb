# frozen_string_literal: true

module GitHubClient
  module Resources
    class Issues
      def initialize(conn:)
        @conn = conn
      end

      def list(owner, repo, state: "open", per_page: 30)
        @conn.get(
          "/repos/#{owner}/#{repo}/issues",
          state: state, per_page: per_page
        ).body
      end

      def get(owner, repo, number)
        @conn.get(
          "/repos/#{owner}/#{repo}/issues/#{number}"
        ).body
      end

      def create(owner:, repo:, title:, **opts)
        resp = @conn.post(
          "/repos/#{owner}/#{repo}/issues",
          opts.merge(title: title)
        )
        resp.body
      end

      def update(owner, repo, number, **attrs)
        @conn.patch(
          "/repos/#{owner}/#{repo}/issues/#{number}",
          attrs
        ).body
      end

      def close(owner, repo, number)
        update(owner, repo, number, state: "closed")
      end
    end
  end
end
