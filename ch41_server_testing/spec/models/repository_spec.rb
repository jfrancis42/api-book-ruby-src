# frozen_string_literal: true

require "rails_helper"

RSpec.describe Repository, type: :model do
  subject { build(:repository) }

  # --- shoulda-matchers one-liners ---
  it { is_expected.to belong_to(:owner).class_name("User") }
  it { is_expected.to validate_presence_of(:name) }
  it { is_expected.to validate_length_of(:name).is_at_most(100) }
  it { is_expected.to validate_numericality_of(:stars).is_greater_than_or_equal_to(0) }

  # --- custom / behavioural specs ---
  it "is invalid with name containing spaces" do
    subject.name = "my project"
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
