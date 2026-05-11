# frozen_string_literal: true

require "rails_helper"

RSpec.describe "File Upload", type: :request do
  let(:owner) { create(:user) }
  let!(:repo) { create(:repository, owner: owner) }
  let(:png_file) do
    fixture_file_upload(
      Rails.root.join("spec/fixtures/files/test.png"),
      "image/png"
    )
  end

  describe "POST /repositories/:id/upload_avatar" do
    context "with valid PNG" do
      it "returns 201 created" do
        post "/repositories/#{repo.id}/upload_avatar",
             params: { avatar: png_file }
        expect(response).to have_http_status(:created)
      end

      it "attaches the file" do
        post "/repositories/#{repo.id}/upload_avatar",
             params: { avatar: png_file }
        body = JSON.parse(response.body, symbolize_names: true)
        expect(body[:attached]).to be true
      end

      it "returns filename" do
        post "/repositories/#{repo.id}/upload_avatar",
             params: { avatar: png_file }
        body = JSON.parse(response.body, symbolize_names: true)
        expect(body[:filename]).to eq("test.png")
      end

      it "persists attachment to repository" do
        post "/repositories/#{repo.id}/upload_avatar",
             params: { avatar: png_file }
        expect(repo.reload.avatar).to be_attached
      end
    end

    context "without file" do
      it "returns 400 bad request" do
        post "/repositories/#{repo.id}/upload_avatar"
        expect(response).to have_http_status(:bad_request)
      end
    end

    context "with non-image file" do
      it "returns 422 for non-image" do
        # Create a temp text file and use fixture_file_upload
        tmp = Tempfile.create(["testfile", ".txt"])
        tmp.write("not an image")
        tmp.rewind
        upload = fixture_file_upload(tmp.path, "text/plain")
        post "/repositories/#{repo.id}/upload_avatar",
             params: { avatar: upload }
        expect(response).to have_http_status(:unprocessable_entity)
        tmp.close
        File.unlink(tmp.path) rescue nil
      end
    end

    context "with missing repository" do
      it "returns 404" do
        post "/repositories/99999/upload_avatar",
             params: { avatar: png_file }
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
