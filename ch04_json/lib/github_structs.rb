# frozen_string_literal: true

GitHubUser = Struct.new(
  :login,
  :name,
  :email,
  :public_repos,
  :followers,
  :html_url,
  keyword_init: true
)

GitHubRepo = Struct.new(
  :id,
  :name,
  :full_name,
  :description,
  :private,
  :stargazers_count,
  :forks_count,
  :language,
  :html_url,
  keyword_init: true
)
