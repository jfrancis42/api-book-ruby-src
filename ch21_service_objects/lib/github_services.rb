# frozen_string_literal: true

require "faraday"

module GitHub
  class Error < StandardError; end
  class CreateError < Error; end
  class NotFoundError < Error; end

  class Client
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

    def create_repo(name:, **opts)
      resp = @conn.post("/user/repos",
        opts.merge(name: name))
      raise CreateError, "Failed" unless resp.status == 201
      resp.body
    end

    def create_label(repo:, name:, color:, **opts)
      resp = @conn.post(
        "/repos/#{ENV.fetch('GITHUB_LOGIN', 'user')}" \
        "/#{repo}/labels",
        opts.merge(name: name, color: color)
      )
      resp.body
    end

    def create_issue(repo:, title:, **opts)
      login = ENV.fetch("GITHUB_LOGIN", "user")
      resp = @conn.post(
        "/repos/#{login}/#{repo}/issues",
        opts.merge(title: title)
      )
      raise CreateError, "Failed" unless resp.status == 201
      resp.body
    end

    def get_labels(owner:, repo:)
      @conn.get(
        "/repos/#{owner}/#{repo}/labels"
      ).body
    end

    def source_labels(owner, repo)
      @conn.get("/repos/#{owner}/#{repo}/labels").body
    end

    def target_labels(owner, repo)
      @conn.get("/repos/#{owner}/#{repo}/labels").body
    end

    def add_label_to_repo(owner:, repo:, name:, color:,
                          description: nil)
      payload = { name: name, color: color }
      payload[:description] = description if description
      resp = @conn.post(
        "/repos/#{owner}/#{repo}/labels", payload
      )
      resp.body
    end
  end

  module Services
    class BaseService
      def self.call(**kwargs)
        new(**kwargs).call
      end
    end

    class CreateRepository < BaseService
      Result = Struct.new(:success?, :repo, :error,
        keyword_init: true)

      def initialize(client:, name:, **opts)
        @client  = client
        @name    = name
        @options = opts
      end

      def call
        repo = @client.create_repo(
          name: @name, **@options
        )
        Result.new(success?: true, repo: repo, error: nil)
      rescue GitHub::Error => e
        Result.new(
          success?: false, repo: nil, error: e.message
        )
      end
    end

    class AddDefaultLabels < BaseService
      DEFAULT_LABELS = [
        { name: "bug",           color: "d73a4a" },
        { name: "enhancement",   color: "a2eeef" },
        { name: "documentation", color: "0075ca" }
      ].freeze

      Result = Struct.new(:success?, :created, :error,
        keyword_init: true)

      def initialize(client:, repo:, owner: nil)
        @client = client
        @repo   = repo
        @owner  = owner
      end

      def call
        created = DEFAULT_LABELS.filter_map do |label|
          @client.create_label(
            repo: @repo,
            name: label[:name],
            color: label[:color]
          )
        rescue GitHub::Error
          nil
        end
        Result.new(
          success?: true, created: created, error: nil
        )
      end
    end

    class MigrateLabels < BaseService
      Result = Struct.new(
        :success?, :created, :skipped, :failed,
        keyword_init: true
      )

      def initialize(
        client:, from_owner:, from_repo:,
        to_owner:, to_repo:
      )
        @client     = client
        @from_owner = from_owner
        @from_repo  = from_repo
        @to_owner   = to_owner
        @to_repo    = to_repo
      end

      def call
        source  = @client.source_labels(@from_owner,
                                         @from_repo)
        existing_names = @client
          .target_labels(@to_owner, @to_repo)
          .map { |l| l[:name] }

        created = 0
        skipped = 0
        failed  = 0

        source.each do |label|
          if existing_names.include?(label[:name])
            skipped += 1
            next
          end
          begin
            @client.add_label_to_repo(
              owner:  @to_owner,
              repo:   @to_repo,
              name:   label[:name],
              color:  label[:color]
            )
            created += 1
          rescue GitHub::Error
            failed += 1
          end
        end

        Result.new(
          success?: failed == 0,
          created:  created,
          skipped:  skipped,
          failed:   failed
        )
      end
    end
  end
end
