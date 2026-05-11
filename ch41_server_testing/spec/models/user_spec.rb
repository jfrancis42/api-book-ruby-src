# frozen_string_literal: true

require "rails_helper"

RSpec.describe User, type: :model do
  subject { build(:user) }

  # --- shoulda-matchers one-liners ---
  it { is_expected.to have_many(:repositories).with_foreign_key(:owner_id).dependent(:destroy) }
  it { is_expected.to validate_presence_of(:login) }
  it { is_expected.to validate_presence_of(:email) }

  # --- custom / behavioural specs ---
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
