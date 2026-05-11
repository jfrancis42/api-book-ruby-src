# frozen_string_literal: true

require "rails_helper"

RSpec.describe Repository, type: :model do
  subject { build(:repository) }

  it "is valid with valid attributes" do
    expect(subject).to be_valid
  end

  it "is invalid without a name" do
    subject.name = nil
    expect(subject).not_to be_valid
  end

  it "is invalid with name containing spaces" do
    subject.name = "my project"
    expect(subject).not_to be_valid
  end

  it "is invalid with stars below zero" do
    subject.stars = -1
    expect(subject).not_to be_valid
  end

  it "is invalid with duplicate name per owner" do
    owner = create(:user)
    create(:repository, owner: owner, name: "myrepo")
    subject.owner = owner
    subject.name  = "myrepo"
    expect(subject).not_to be_valid
  end

  it "allows same name for different owners" do
    create(:repository, name: "myrepo")
    other_owner = create(:user)
    subject.owner = other_owner
    subject.name  = "myrepo"
    expect(subject).to be_valid
  end

  it "belongs to an owner" do
    owner = create(:user)
    repo  = create(:repository, owner: owner)
    expect(repo.owner).to eq(owner)
  end
end
