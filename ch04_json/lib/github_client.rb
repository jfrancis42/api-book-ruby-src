# frozen_string_literal: true

require "faraday"
require_relative "github_structs"

module GitHub
  class ParseError < StandardError; end

  class Client
    BASE_URL = "https://api.github.com"

    def initialize(token: nil)
      @conn = Faraday.new(url: BASE_URL) do |f|
        f.request  :json
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["Accept"]     = "application/json"
        f.headers["User-Agent"] = "ruby-on-the-wire/1.0"
        if token
          f.headers["Authorization"] = "Bearer #{token}"
        end
      end
    end

    def user(login)
      resp = @conn.get("/users/#{login}")
      raw = resp.body
      GitHubUser.new(**raw.slice(
        :login, :name, :email,
        :public_repos, :followers, :html_url
      ))
    end

    def repo(owner, name)
      resp = @conn.get("/repos/#{owner}/#{name}")
      raw = resp.body
      GitHubRepo.new(**raw.slice(
        :id, :name, :full_name, :description,
        :private, :stargazers_count,
        :forks_count, :language, :html_url
      ))
    end

    def repos(login)
      resp = @conn.get("/users/#{login}/repos")
      resp.body.map do |raw|
        GitHubRepo.new(**raw.slice(
          :id, :name, :full_name, :description,
          :private, :stargazers_count,
          :forks_count, :language, :html_url
        ))
      end
    end

    def rate_limit
      resp = @conn.get("/rate_limit")
      resp.body.dig(:rate, :resources, :core, :remaining)
    rescue StandardError
      nil
    end
  end
end
