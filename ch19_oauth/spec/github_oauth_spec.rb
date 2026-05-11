# frozen_string_literal: true

require "json"
require "webmock/rspec"
require "tmpdir"
require_relative "../lib/github_oauth"

RSpec.describe GitHub::DeviceFlow do
  let(:client_id) { "test_client_id" }
  subject(:flow) do
    described_class.new(client_id: client_id)
  end

  let(:device_code_resp) do
    {
      device_code:       "abc_device",
      user_code:         "ABC-DEF",
      verification_uri:  "https://github.com/login/device",
      expires_in:        900,
      interval:          1
    }
  end

  describe "#authorize" do
    let(:token_pending_resp) do
      { error: "authorization_pending" }
    end
    let(:token_success_resp) do
      { access_token: "gho_thetoken123" }
    end

    before do
      stub_request(
        :post, "https://github.com/login/device/code"
      ).to_return(
        status: 200,
        body: JSON.generate(device_code_resp),
        headers: { "Content-Type" => "application/json" }
      )

      stub_request(
        :post,
        "https://github.com/login/oauth/access_token"
      )
        .to_return(
          status: 200,
          body: JSON.generate(token_pending_resp),
          headers: { "Content-Type" => "application/json" }
        )
        .then
        .to_return(
          status: 200,
          body: JSON.generate(token_success_resp),
          headers: { "Content-Type" => "application/json" }
        )
    end

    it "yields device code info" do
      yielded = nil
      allow(flow).to receive(:sleep)
      flow.authorize { |codes| yielded = codes }
      expect(yielded[:user_code]).to eq("ABC-DEF")
    end

    it "returns the access token after pending" do
      allow(flow).to receive(:sleep)
      token = flow.authorize
      expect(token).to eq("gho_thetoken123")
    end
  end
end

RSpec.describe GitHub::TokenStore do
  let(:tmpdir) { Dir.mktmpdir }
  let(:path)   { File.join(tmpdir, "token") }
  subject(:store) { described_class.new(path: path) }

  after { FileUtils.rm_rf(tmpdir) }

  describe "#store and #load" do
    it "round-trips the token" do
      store.store("gho_test123")
      expect(store.load).to eq("gho_test123")
    end
  end

  describe "#load" do
    it "returns nil when file does not exist" do
      expect(store.load).to be_nil
    end
  end

  describe "#expired?" do
    it "returns true when file does not exist" do
      expect(store.expired?).to be true
    end

    it "returns false for a newly written file" do
      store.store("token")
      expect(store.expired?(max_age_days: 30)).to be false
    end

    it "returns true when file is older than threshold" do
      store.store("token")
      old_time = Time.now - (31 * 86_400)
      allow(File).to receive(:mtime).and_return(old_time)
      expect(store.expired?(max_age_days: 30)).to be true
    end
  end
end
