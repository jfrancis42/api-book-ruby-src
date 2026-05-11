# frozen_string_literal: true

module Search
  class RepositoriesController < ApplicationController
    def index
      query = params.require(:q)
      like  = "%#{Repository.sanitize_sql_like(query)}%"
      repos = Repository
                .where("name LIKE ? OR description LIKE ?", like, like)
                .order(stars: :desc)
                .limit(20)

      render json: {
        data: repos.map { |r|
               { id: r.id, name: r.name, description: r.description,
                 stars: r.stars }
             },
        meta: { total: repos.length, query: query }
      }
    rescue ActionController::ParameterMissing => e
      render json: { error: e.message }, status: :bad_request
    end
  end
end
