# frozen_string_literal: true

module V2
  class RepositoriesController < V1::ApplicationController
    REPOS = V1::RepositoriesController::REPOS

    def index
      render json: REPOS.map { |r|
        { id: r[:id], name: r[:name],
          full_name: "org/#{r[:name]}" }
      }
    end
  end
end
