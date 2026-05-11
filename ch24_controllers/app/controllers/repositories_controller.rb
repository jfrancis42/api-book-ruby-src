# frozen_string_literal: true

class RepositoriesController < ApplicationController
  REPOS = [
    { id: 1, name: "rails",    stars: 54_000, description: "Web framework" },
    { id: 2, name: "devise",   stars: 23_000, description: "Auth solution" },
    { id: 3, name: "sidekiq",  stars: 13_000, description: "Background jobs" }
  ].freeze

  before_action :set_repository, only: %i[show update destroy]

  def index
    render json: REPOS
  end

  def show
    render json: @repository
  end

  def create
    permitted = repo_params.to_h.transform_keys(&:to_sym)
    render json: permitted.merge(id: rand(1000..9999)),
           status: :created
  end

  def update
    render json: @repository.merge(repo_params.to_h.transform_keys(&:to_sym))
  end

  def destroy
    head :no_content
  end

  private

  def set_repository
    @repository = REPOS.find { |r| r[:id] == params[:id].to_i }
    render json: { error: "Not found" }, status: :not_found unless @repository
  end

  def repo_params
    params.require(:repository).permit(:name, :description)
  end
end
