# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Mini-GitHub API end-to-end", type: :request do
  let!(:user) { create(:user, password: "secret123") }

  it "supports the full repository lifecycle" do
    hdrs = login_as(user, password: "secret123")

    # Create repository
    post_json "/v1/repositories",
              { repository: { name: "my-repo", description: "Initial" } },
              headers: hdrs
    expect(response).to have_http_status(:created)
    repo_id = json_body[:data][:id]

    # Read it back
    get "/v1/repositories/#{repo_id}", headers: hdrs
    expect(json_body[:data][:name]).to eq("my-repo")

    # Update it
    patch_json "/v1/repositories/#{repo_id}",
               { repository: { description: "Updated" } },
               headers: hdrs
    expect(json_body[:data][:description]).to eq("Updated")

    # Create an issue
    post_json "/v1/repositories/#{repo_id}/issues",
              { issue: { title: "First issue", body: "Details here" } },
              headers: hdrs
    expect(response).to have_http_status(:created)
    issue_id = json_body[:data][:id]

    # List issues
    get "/v1/repositories/#{repo_id}/issues", headers: hdrs
    expect(json_body[:data].length).to eq(1)

    # Close the issue
    patch_json "/v1/repositories/#{repo_id}/issues/#{issue_id}",
               { issue: { state: "closed" } },
               headers: hdrs
    expect(json_body[:data][:state]).to eq("closed")

    # Delete the repository
    delete "/v1/repositories/#{repo_id}", headers: hdrs
    expect(response).to have_http_status(:no_content)

    # Confirm gone
    get "/v1/repositories/#{repo_id}", headers: hdrs
    expect(response).to have_http_status(:not_found)
  end
end
