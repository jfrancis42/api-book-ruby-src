# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  it "is valid with valid attributes" do
    expect(subject).to be_valid
  end

  it "is invalid without a login" do
    subject.login = nil
    expect(subject).not_to be_valid
  end

  it "is invalid without an email" do
    subject.email = nil
    expect(subject).not_to be_valid
  end

  it "is invalid with a duplicate login (case-insensitive)" do
    create(:user, login: "matz")
    subject.login = "MATZ"
    expect(subject).not_to be_valid
  end

  it "can have many repositories" do
    user = create(:user)
    create_list(:repository, 3, owner: user)
    expect(user.repositories.count).to eq(3)
  end

  it "destroys repositories when user is destroyed" do
    user = create(:user)
    create(:repository, owner: user)
    expect { user.destroy }.to change(Repository, :count).by(-1)
  end
end
