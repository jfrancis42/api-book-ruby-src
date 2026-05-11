# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_services"

RSpec.describe GitHub::Services::CreateRepository do
  let(:client) { instance_double(GitHub::Client) }
  let(:repo_data) { { id: 1, name: "test", html_url: "..." } }

  describe "#call (instance method)" do
    it "returns success result on success" do
      allow(client).to receive(:create_repo)
        .with(name: "test", description: "desc")
        .and_return(repo_data)

      result = described_class.new(
        client:      client,
        name:        "test",
        description: "desc"
      ).call

      expect(result.success?).to be true
      expect(result.repo[:name]).to eq("test")
    end

    it "returns failure result on error" do
      allow(client).to receive(:create_repo)
        .and_raise(GitHub::CreateError, "Already exists")

      result = described_class.new(
        client: client, name: "test"
      ).call

      expect(result.success?).to be false
      expect(result.error).to include("Already exists")
    end
  end

  describe ".call (class method)" do
    it "accepts keyword arguments" do
      allow(client).to receive(:create_repo)
        .and_return(repo_data)

      result = described_class.call(
        client: client, name: "test"
      )
      expect(result.success?).to be true
    end
  end
end

RSpec.describe GitHub::Services::MigrateLabels do
  let(:client) { instance_double(GitHub::Client) }

  let(:source_labels) do
    [
      { name: "bug",         color: "d73a4a" },
      { name: "enhancement", color: "a2eeef" },
      { name: "existing",    color: "cccccc" }
    ]
  end

  let(:target_labels) do
    [{ name: "existing", color: "cccccc" }]
  end

  before do
    allow(client).to receive(:source_labels)
      .with("src-owner", "src-repo")
      .and_return(source_labels)
    allow(client).to receive(:target_labels)
      .with("dst-owner", "dst-repo")
      .and_return(target_labels)
    allow(client).to receive(:add_label_to_repo)
      .and_return({ name: "any" })
  end

  describe "#call" do
    subject(:result) do
      described_class.new(
        client:     client,
        from_owner: "src-owner", from_repo: "src-repo",
        to_owner:   "dst-owner", to_repo:   "dst-repo"
      ).call
    end

    it "creates new labels" do
      expect(result.created).to eq(2)
    end

    it "skips existing labels" do
      expect(result.skipped).to eq(1)
    end

    it "is successful when no failures" do
      expect(result.success?).to be true
    end
  end
end
