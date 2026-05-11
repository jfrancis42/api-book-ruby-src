# frozen_string_literal: true

module GitHubStubs
  BASE = "https://api.github.com"

  def stub_github_user(login, data = {})
    defaults = { login: login,
                 name: login.capitalize }
    stub_request(:get, "#{BASE}/users/#{login}")
      .to_return(
        status: 200,
        body: JSON.generate(defaults.merge(data)),
        headers: { "Content-Type" => "application/json" }
      )
  end

  def stub_github_repos(login, repos)
    stub_request(:get, "#{BASE}/users/#{login}/repos")
      .with(query: hash_including(per_page: "30"))
      .to_return(
        status: 200,
        body: JSON.generate(repos),
        headers: { "Content-Type" => "application/json" }
      )
  end

  def stub_github_error(method, path, status:, message:)
    stub_request(method, "#{BASE}#{path}")
      .to_return(
        status: status,
        body: JSON.generate(message: message),
        headers: { "Content-Type" => "application/json" }
      )
  end
end
