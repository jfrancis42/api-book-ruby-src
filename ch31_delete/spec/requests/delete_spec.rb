# frozen_string_literal: true

require "rails_helper"

RSpec.describe "DELETE endpoints", type: :request do
  describe "DELETE /repositories/:id" do
    let!(:repo) { create(:repository) }

    it "returns 204 no content" do
      delete "/repositories/#{repo.id}"
      expect(response).to have_http_status(:no_content)
    end

    it "returns empty body" do
      delete "/repositories/#{repo.id}"
      expect(response.body).to be_empty
    end

    it "removes the record from the database" do
      expect {
        delete "/repositories/#{repo.id}"
      }.to change(Repository, :count).by(-1)
    end

    it "returns 404 for non-existent repo" do
      delete "/repositories/99999"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /users/:id" do
    let!(:user) { create(:user) }

    it "returns 204 no content" do
      delete "/users/#{user.id}"
      expect(response).to have_http_status(:no_content)
    end

    it "cascades to repositories" do
      create_list(:repository, 2, owner: user)
      expect {
        delete "/users/#{user.id}"
      }.to change(Repository, :count).by(-2)
    end

    it "returns 404 for non-existent user" do
      delete "/users/99999"
      expect(response).to have_http_status(:not_found)
    end
  end
end
