# frozen_string_literal: true

class RepositoriesController < ApplicationController
  MAX_SIZE = 5.megabytes

  def show
    repository = Repository.find(params[:id])
    render json: {
      id: repository.id,
      name: repository.name,
      avatar_attached: repository.avatar.attached?
    }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Not found" }, status: :not_found
  end

  def upload_avatar
    repository = Repository.find(params[:id])
    file = params[:avatar]

    unless file
      return render json: { error: "No file provided" },
                    status: :bad_request
    end

    if file.content_type !~ /\Aimage\//
      return render json: { error: "Must be an image" },
                    status: :unprocessable_entity
    end

    if file.size > MAX_SIZE
      return render json: { error: "File too large (max 5MB)" },
                    status: :unprocessable_entity
    end

    repository.avatar.attach(file)
    render json: {
      attached:     true,
      filename:     repository.avatar.filename.to_s,
      content_type: repository.avatar.content_type,
      byte_size:    repository.avatar.byte_size
    }, status: :created
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Not found" }, status: :not_found
  end
end
