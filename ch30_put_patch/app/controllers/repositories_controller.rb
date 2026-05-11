# frozen_string_literal: true

class RepositoriesController < ApplicationController
  def index
    scope = Repository.all
    scope = scope.search(params[:q]) if params[:q].present?
    scope = scope.public_repos      if params[:public] == "true"
    scope = scope.by_stars          if params[:sort] == "stars"

    render json: scope.map { |r|
      { id: r.id, name: r.name, description: r.description,
        stars: r.stars, private: r.private }
    }
  end

  def show
    repository = Repository.find(params[:id])
    render json: {
      id: repository.id, name: repository.name,
      description: repository.description,
      stars: repository.stars, private: repository.private,
      owner: repository.owner.login
    }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Not found" }, status: :not_found
  end

  def create
    owner = User.find(params.dig(:repository, :owner_id) || 1)
    repository = owner.repositories.build(repo_params)

    if repository.save
      render json: serialize_repo(repository),
             status: :created,
             location: repository_url(repository)
    else
      render json: {
               error:   "Validation failed",
               details: repository.errors.to_hash
             },
             status: :unprocessable_entity
    end
  end

  def update
    repository = Repository.find(params[:id])
    if repository.update(repo_params)
      render json: serialize_repo(repository)
    else
      render json: {
               error:   "Validation failed",
               details: repository.errors.to_hash
             },
             status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Not found" }, status: :not_found
  end

  private

  def repo_params
    params.require(:repository).permit(:name, :description, :private, :stars)
  end

  def serialize_repo(repo)
    { id: repo.id, name: repo.name, description: repo.description,
      stars: repo.stars, private: repo.private }
  end
end
