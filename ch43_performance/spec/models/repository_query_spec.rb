# frozen_string_literal: true

require "rails_helper"

RSpec.describe Repository, type: :model do
  let(:owner) { create(:user) }

  describe ".search" do
    before do
      create(:repository, owner: owner, name: "rails",
             description: "Web framework")
      create(:repository, owner: create(:user), name: "devise",
             description: "Auth gem")
      create(:repository, owner: create(:user), name: "nokogiri",
             description: "XML parser")
    end

    it "returns repos matching by name" do
      expect(Repository.search("rails").count).to eq(1)
    end

    it "returns repos matching by description" do
      expect(Repository.search("Auth").count).to eq(1)
    end

    it "returns no results for no match" do
      expect(Repository.search("zzznomatch").count).to eq(0)
    end
  end

  describe ".public_repos" do
    before do
      create(:repository, owner: owner, private: false)
      create(:repository, owner: create(:user), private: true)
    end

    it "returns only public repos" do
      expect(Repository.public_repos.count).to eq(1)
    end
  end

  describe ".popular" do
    before do
      create(:repository, owner: owner, stars: 50)
      create(:repository, owner: create(:user), stars: 200)
    end

    it "returns repos with 100+ stars" do
      expect(Repository.popular.count).to eq(1)
    end
  end

  describe ".by_stars" do
    before do
      create(:repository, owner: owner, stars: 10)
      create(:repository, owner: create(:user), stars: 500)
      create(:repository, owner: create(:user), stars: 100)
    end

    it "orders by stars descending" do
      stars = Repository.by_stars.pluck(:stars)
      expect(stars).to eq([500, 100, 10])
    end
  end
end
