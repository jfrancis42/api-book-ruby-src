# frozen_string_literal: true

require "json"
require "webmock/rspec"
require_relative "../lib/github_client"

RSpec.describe GitHub::RepoUpdater do
  let(:token) { "fake_token" }
  subject(:updater) { described_class.new(token: token) }
  let(:base) { "https://api.github.com" }

  describe "#update_repo" do
    it "sends PATCH with the given attrs" do
      stub_request(
        :patch, "#{base}/repos/myuser/myrepo"
      ).with(
        body: hash_including(description: "new desc")
      ).to_return(
        status: 200,
        body: JSON.generate(
          name: "myrepo", description: "new desc"
        ),
        headers: { "Content-Type" => "application/json" }
      )
      result = updater.update_repo(
        "myuser", "myrepo", description: "new desc"
      )
      expect(result[:description]).to eq("new desc")
    end
  end

  describe "#close_issue" do
    before do
      stub_request(
        :patch,
        "#{base}/repos/myuser/myrepo/issues/42"
      ).with(
        body: hash_including(state: "closed")
      ).to_return(
        status: 200,
        body: JSON.generate(number: 42, state: "closed"),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "patches the issue state to closed" do
      result = updater.close_issue(
        "myuser", "myrepo", 42
      )
      expect(result[:state]).to eq("closed")
    end
  end

  describe "#toggle_private" do
    before do
      stub_request(
        :get, "#{base}/repos/myuser/myrepo"
      ).to_return(
        status: 200,
        body: JSON.generate(name: "myrepo", private: false),
        headers: { "Content-Type" => "application/json" }
      )
      stub_request(
        :patch, "#{base}/repos/myuser/myrepo"
      ).with(
        body: hash_including(private: true)
      ).to_return(
        status: 200,
        body: JSON.generate(name: "myrepo", private: true),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "flips private from false to true" do
      result = updater.toggle_private("myuser", "myrepo")
      expect(result[:private]).to be true
    end
  end

  describe "#delete_repo" do
    context "when successful (204)" do
      before do
        stub_request(
          :delete, "#{base}/repos/myuser/myrepo"
        ).to_return(status: 204, body: "")
      end

      it "returns true" do
        expect(updater.delete_repo("myuser", "myrepo"))
          .to be true
      end
    end

    context "when forbidden (403)" do
      before do
        stub_request(
          :delete, "#{base}/repos/myuser/myrepo"
        ).to_return(
          status: 403,
          body: JSON.generate(message: "Forbidden"),
          headers: { "Content-Type" => "application/json" }
        )
      end

      it "raises UpdateError" do
        expect {
          updater.delete_repo("myuser", "myrepo")
        }.to raise_error(GitHub::UpdateError, /Forbidden/)
      end
    end

    context "when not found (404)" do
      before do
        stub_request(
          :delete, "#{base}/repos/myuser/myrepo"
        ).to_return(status: 404, body: "")
      end

      it "raises NotFoundError" do
        expect {
          updater.delete_repo("myuser", "myrepo")
        }.to raise_error(GitHub::NotFoundError)
      end
    end
  end
end

RSpec.describe GitHub::IssueManager do
  let(:token) { "fake_token" }
  let(:base)  { "https://api.github.com" }
  subject(:mgr) do
    described_class.new(
      token: token, owner: "user", repo: "repo"
    )
  end

  describe "#unlock" do
    it "handles 204 from DELETE" do
      stub_request(
        :delete,
        "#{base}/repos/user/repo/issues/42/lock"
      ).to_return(status: 204, body: "")

      expect(mgr.unlock(42)).to be true
    end
  end
end

RSpec.describe GitHub::LabelManager do
  let(:token) { "fake_token" }
  let(:base)  { "https://api.github.com" }
  subject(:mgr) do
    described_class.new(
      token: token, owner: "user", repo: "myrepo"
    )
  end

  describe "#list" do
    before do
      stub_request(
        :get, "#{base}/repos/user/myrepo/labels"
      ).to_return(
        status: 200,
        body: JSON.generate([
          { name: "bug", color: "d73a4a" },
          { name: "enhancement", color: "a2eeef" }
        ]),
        headers: { "Content-Type" => "application/json" }
      )
    end

    it "returns array of labels" do
      result = mgr.list
      expect(result.length).to eq(2)
      expect(result.first[:name]).to eq("bug")
    end
  end

  describe "#delete" do
    it "returns true on 204" do
      stub_request(
        :delete,
        "#{base}/repos/user/myrepo/labels/bug"
      ).to_return(status: 204, body: "")

      expect(mgr.delete("bug")).to be true
    end
  end
end
