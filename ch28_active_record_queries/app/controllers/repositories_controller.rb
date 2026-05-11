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
end
