# frozen_string_literal: true

class RepositoriesController < ApplicationController
  REPOS = [
    { id: 1, name: "rails",   stars: 54_000 },
    { id: 2, name: "devise",  stars: 23_000 },
    { id: 3, name: "sidekiq", stars: 13_000 }
  ].freeze

  before_action :set_repository, only: %i[show update destroy]

  def index
    render_collection(
      REPOS.map { |r| RepositorySerializer.new(r) },
      meta: { total: REPOS.length }
    )
  end

  def show
    render_resource(RepositorySerializer.new(@repository))
  end

  def create
    permitted = repo_params.to_h.transform_keys(&:to_sym)
    repo = permitted.merge(id: rand(1000..9999), stars: 0)
    render json: { data: RepositorySerializer.new(repo) },
           status: :created
  end

  def update
    changes = repo_params.to_h.each_with_object({}) do |(k, v), h|
      h[k.to_sym] = v
    end
    updated = @repository.merge(changes)
    render_resource(RepositorySerializer.new(updated))
  end

  def destroy
    head :no_content
  end

  private

  def set_repository
    @repository = REPOS.find { |r| r[:id] == params[:id].to_i }
    render_error("Not found", status: :not_found) unless @repository
  end

  def repo_params
    params.require(:repository).permit(:name, :description, :stars)
  end
end
