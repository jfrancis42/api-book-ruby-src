# frozen_string_literal: true

module V1
  class RepositoriesController < ApplicationController
    REPOS = [
      { id: 1, name: "rails",  stars: 54_000 },
      { id: 2, name: "devise", stars: 23_000 }
    ].freeze

    def index
      render json: REPOS.map { |r| { id: r[:id], name: r[:name] } }
    end

    def show
      repo = REPOS.find { |r| r[:id] == params[:id].to_i }
      return render_error("Not found", status: :not_found) unless repo
      render json: { id: repo[:id], name: repo[:name] }
    end
  end
end
