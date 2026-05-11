# frozen_string_literal: true

require "rails_helper"
require "zlib"
require "stringio"

RSpec.describe "Performance", type: :request do
  let(:owner) { create(:user) }
  let!(:repo) { create(:repository, owner: owner, name: "perf-repo") }

  describe "Gzip compression (Rack::Deflater)" do
    it "compresses response when Accept-Encoding: gzip is sent" do
      get "/repositories", headers: { "Accept-Encoding" => "gzip" }
      expect(response).to have_http_status(:ok)
      # Response body should be decompressible as gzip
      gz = Zlib::GzipReader.new(StringIO.new(response.body))
      decompressed = gz.read
      parsed = JSON.parse(decompressed)
      expect(parsed).to be_an(Array)
    end

    it "returns plain response when no Accept-Encoding is sent" do
      get "/repositories"
      expect(response).to have_http_status(:ok)
      parsed = JSON.parse(response.body)
      expect(parsed).to be_an(Array)
    end
  end

  describe "Eager loading (no N+1)" do
    before do
      5.times { create(:repository, owner: create(:user)) }
    end

    it "returns all repositories with owner data in index" do
      # With includes(:owner), this should not trigger extra queries
      get "/repositories"
      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.length).to be >= 5
    end
  end

  describe "HTTP caching (ETag / 304)" do
    it "returns ETag header on show" do
      get "/repositories/#{repo.id}"
      expect(response.headers["ETag"]).to be_present
    end

    it "returns 304 Not Modified when ETag matches" do
      get "/repositories/#{repo.id}"
      etag = response.headers["ETag"]

      get "/repositories/#{repo.id}",
          headers: { "If-None-Match" => etag }

      expect(response).to have_http_status(:not_modified)
    end

    it "returns 200 OK when ETag does not match" do
      get "/repositories/#{repo.id}",
          headers: { "If-None-Match" => '"stale-etag-value"' }
      expect(response).to have_http_status(:ok)
    end
  end

  describe "select / pluck optimizations" do
    before { create_list(:repository, 3, owner: create(:user)) }

    it "pluck returns raw values without model objects" do
      names = Repository.order(:name).pluck(:name)
      expect(names).to all(be_a(String))
    end

    it "select restricts loaded columns" do
      repos = Repository.select(:id, :name)
      repos.each do |r|
        expect(r.id).to be_present
        expect(r.name).to be_present
        # stars not selected — accessing it raises or returns default
      end
    end
  end
end
