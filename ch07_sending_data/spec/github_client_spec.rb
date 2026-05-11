# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::RepoCreator do
  let(:token) { "fake_token" }
  subject(:creator) { described_class.new(token: token) }

  describe "#create_repo" do
    let(:response_body) do
      {
        id: 12345,
        name: "test-repo",
        html_url: "https://github.com/user/test-repo",
        clone_url: "https://github.com/user/test-repo.git"
      }
    end

    before do
      stub_request(
        :post, "https://api.github.com/user/repos"
      ).with(
        body: hash_including(name: "test-repo"),
        headers: { "Content-Type" => "application/json" }
      ).to_return(
        status: 201,
        body: JSON.generate(response_body),
        headers: {
          "Content-Type" => "application/json",
          "Location" =>
            "https://api.github.com/repos/user/test-repo"
        }
      )
    end

    it "returns the created repo hash" do
      result = creator.create_repo(name: "test-repo")
      expect(result[:name]).to eq("test-repo")
      expect(result[:id]).to eq(12345)
    end

    it "raises CreateError on non-201 response" do
      stub_request(
        :post, "https://api.github.com/user/repos"
      ).to_return(
        status: 422,
        body: JSON.generate(
          message: "Repository creation failed",
          errors: [{ message: "name already exists" }]
        ),
        headers: { "Content-Type" => "application/json" }
      )
      expect {
        creator.create_repo(name: "test-repo")
      }.to raise_error(GitHub::CreateError, /422/)
    end
  end

  describe "#fork_repo" do
    before do
      stub_request(
        :post,
        "https://api.github.com/repos/ruby/ruby/forks"
      ).to_return(
        status: 202,
        body: JSON.generate(
          id: 99, name: "ruby",
          full_name: "myuser/ruby"
        ),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "returns the forked repo on 202" do
      result = creator.fork_repo(owner: "ruby", repo: "ruby")
      expect(result[:full_name]).to eq("myuser/ruby")
    end
  end

  describe "#create_release" do
    before do
      stub_request(
        :post,
        "https://api.github.com/repos/myuser/myrepo/releases"
      ).with(
        body: hash_including(
          tag_name: "v1.0.0",
          draft: false
        )
      ).to_return(
        status: 201,
        body: JSON.generate(
          id: 1, tag_name: "v1.0.0",
          name: "v1.0.0", draft: false
        ),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "sends tag_name in the body" do
      result = creator.create_release(
        owner: "myuser", repo: "myrepo",
        tag_name: "v1.0.0"
      )
      expect(result[:tag_name]).to eq("v1.0.0")
    end
  end
end

RSpec.describe GitHub::GistClient do
  let(:token) { "fake_token" }
  subject(:client) { described_class.new(token: token) }

  describe "#create" do
    it "transforms files hash to API format" do
      stub_request(
        :post, "https://api.github.com/gists"
      ).with(
        body: hash_including(
          files: {
            "hello.rb" => { content: "puts 'hello'" }
          }
        )
      ).to_return(
        status: 201,
        body: JSON.generate(
          id: "abc123",
          description: "My gist"
        ),
        headers: { "Content-Type" => "application/json" }
      )

      result = client.create(
        description: "My gist",
        files: { "hello.rb" => "puts 'hello'" }
      )
      expect(result[:id]).to eq("abc123")
    end
  end
end
