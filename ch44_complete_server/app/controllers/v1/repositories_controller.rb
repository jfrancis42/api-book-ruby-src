# frozen_string_literal: true

module V1
  class RepositoriesController < ApplicationController
    before_action :set_repository, only: %i[show update destroy]

    PER_PAGE = 20

    def index
      repos = Repository
                .includes(:owner)
                .order(stars: :desc)
                .page(params[:page])
                .per(PER_PAGE)

      render json: {
        data: repos.map { |r| RepositorySerializer.new(r).as_json },
        meta: { total: repos.total_count, page: repos.current_page,
                per_page: PER_PAGE, pages: repos.total_pages }
      }
    end

    def show
      render json: { data: RepositorySerializer.new(@repository).as_json }
    end

    def create
      repo = current_user.repositories.build(repo_params)
      if repo.save
        render json: { data: RepositorySerializer.new(repo).as_json },
               status: :created,
               location: v1_repository_url(repo)
      else
        render_error("Validation failed",
                     status: :unprocessable_entity,
                     details: repo.errors.to_hash)
      end
    end

    def update
      if @repository.update(repo_params)
        render json: { data: RepositorySerializer.new(@repository).as_json }
      else
        render_error("Validation failed",
                     status: :unprocessable_entity,
                     details: @repository.errors.to_hash)
      end
    end

    def destroy
      @repository.destroy!
      head :no_content
    end

    private

    def set_repository
      @repository = Repository.find(params[:id])
    end

    def repo_params
      params.require(:repository).permit(:name, :description, :private)
    end
  end
end
