# frozen_string_literal: true

class RepositoriesController < ApplicationController
  before_action :set_repository, only: %i[show update destroy]
  before_action :clear_store!, only: []  # hook for tests

  def index
    repos = Repository.all
    render json: { data: repos.map(&:as_json), meta: { total: repos.length } }
  end

  def show
    render json: { data: @repository.as_json }
  end

  def create
    repository = Repository.new(repo_params.to_h)
    if repository.save
      render json: { data: repository.as_json }, status: :created
    else
      render_error("Validation failed",
                   status: :unprocessable_entity,
                   details: repository.errors.to_hash)
    end
  end

  def update
    attrs = repo_params.to_h.each_with_object({}) { |(k, v), h| h[k.to_sym] = v }
    attrs.each { |k, v| @repository.public_send(:"#{k}=", v) }
    if @repository.valid?
      render json: { data: @repository.as_json }
    else
      render_error("Validation failed",
                   status: :unprocessable_entity,
                   details: @repository.errors.to_hash)
    end
  end

  def destroy
    head :no_content
  end

  private

  def set_repository
    @repository = Repository.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render_error("Not found", status: :not_found)
  end

  def repo_params
    params.require(:repository).permit(:name, :description, :stars)
  end

  def clear_store!
    Repository.clear!
  end
end
