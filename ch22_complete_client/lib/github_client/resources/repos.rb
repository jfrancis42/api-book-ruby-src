# frozen_string_literal: true

module GitHubClient
  module Resources
    class Repos
      def initialize(conn:)
        @conn = conn
      end

      def get(owner, name)
        @conn.get("/repos/#{owner}/#{name}").body
      end

      def list(login, type: "public", per_page: 30)
        @conn.get("/users/#{login}/repos",
          type: type, per_page: per_page).body
      end

      def create(name:, **opts)
        resp = @conn.post("/user/repos",
          opts.merge(name: name))
        raise CreateError, "Create failed" \
          unless resp.status == 201
        resp.body
      end

      def update(owner, name, **attrs)
        @conn.patch(
          "/repos/#{owner}/#{name}", attrs
        ).body
      end

      def delete(owner, name)
        resp = @conn.delete("/repos/#{owner}/#{name}")
        resp.status == 204
      end

      def each_page(owner, name,
                    resource: "issues", **params)
        return enum_for(
          :each_page, owner, name,
          resource: resource, **params
        ) unless block_given?

        url = nil
        loop do
          resp = if url
            @conn.get(url)
          else
            @conn.get(
              "/repos/#{owner}/#{name}/#{resource}",
              params.merge(per_page: 100)
            )
          end
          yield resp.body
          links = parse_links(resp.headers["link"])
          break unless links[:next]
          url = links[:next]
        end
      end

      private

      def parse_links(header)
        return {} unless header
        header.scan(/<([^>]+)>;\s*rel="([^"]+)"/)
              .each_with_object({}) { |(u, r), h|
                h[r.to_sym] = u
              }
      end
    end
  end
end
