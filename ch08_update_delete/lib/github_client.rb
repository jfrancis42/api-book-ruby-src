# frozen_string_literal: true

require "faraday"

module GitHub
  class UpdateError   < StandardError; end
  class DeleteError   < StandardError; end
  class NotFoundError < StandardError; end

  class RepoUpdater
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

    def update_repo(owner, name, **attrs)
      resp = @conn.patch(
        "/repos/#{owner}/#{name}", attrs
      )
      raise UpdateError, error_message(resp) \
        unless resp.success?
      resp.body
    end

    def update_issue(owner, repo, number, **attrs)
      resp = @conn.patch(
        "/repos/#{owner}/#{repo}/issues/#{number}",
        attrs
      )
      raise UpdateError, error_message(resp) \
        unless resp.success?
      resp.body
    end

    def close_issue(owner, repo, number)
      update_issue(owner, repo, number, state: "closed")
    end

    def rename_repo(owner, old_name, new_name)
      update_repo(owner, old_name, name: new_name)
    end

    def toggle_private(owner, repo_name)
      repo = @conn.get(
        "/repos/#{owner}/#{repo_name}"
      ).body
      update_repo(owner, repo_name,
        private: !repo[:private])
    end

    def delete_repo(owner, name)
      resp = @conn.delete("/repos/#{owner}/#{name}")
      case resp.status
      when 204
        true
      when 403
        raise UpdateError,
          "Forbidden: not owner or admin"
      when 404
        raise NotFoundError,
          "#{owner}/#{name} not found"
      else
        raise DeleteError,
          "Delete failed (#{resp.status})"
      end
    end

    private

    def error_message(resp)
      msg = resp.body.is_a?(Hash) ?
        resp.body[:message] : resp.body.to_s
      "GitHub error (#{resp.status}): #{msg}"
    end
  end

  class LabelManager
    BASE_URL = "https://api.github.com"

    def initialize(token:, owner:, repo:)
      @owner = owner
      @repo  = repo
      @conn  = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["Authorization"] = "Bearer #{token}"
        f.headers["Accept"]        = "application/json"
        f.headers["User-Agent"]    = "ruby-on-the-wire/1.0"
      end
    end

    def list
      @conn.get(
        "/repos/#{@owner}/#{@repo}/labels"
      ).body
    end

    def create(name:, color:, description: nil)
      payload = { name: name, color: color }
      payload[:description] = description if description
      resp = @conn.post(
        "/repos/#{@owner}/#{@repo}/labels", payload
      )
      resp.body
    end

    def update(name, **attrs)
      resp = @conn.patch(
        "/repos/#{@owner}/#{@repo}/labels/#{name}",
        attrs
      )
      resp.body
    end

    def delete(name)
      resp = @conn.delete(
        "/repos/#{@owner}/#{@repo}/labels/#{name}"
      )
      resp.status == 204
    end
  end

  class IssueManager
    BASE_URL = "https://api.github.com"

    def initialize(token:, owner:, repo:)
      @owner = owner
      @repo  = repo
      @conn  = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["Authorization"] = "Bearer #{token}"
        f.headers["Accept"]        = "application/json"
        f.headers["User-Agent"]    = "ruby-on-the-wire/1.0"
      end
    end

    def close(number)
      resp = @conn.patch(
        "/repos/#{@owner}/#{@repo}/issues/#{number}",
        state: "closed"
      )
      resp.body
    end

    def unlock(number)
      resp = @conn.delete(
        "/repos/#{@owner}/#{@repo}/issues/#{number}/lock"
      )
      resp.status == 204
    end
  end
end
