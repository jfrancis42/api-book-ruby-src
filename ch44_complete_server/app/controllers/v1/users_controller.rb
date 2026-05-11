# frozen_string_literal: true

module V1
  class UsersController < ApplicationController
    def index
      users = User.all.order(:login)
      render json: { data: users.map { |u| UserSerializer.new(u).as_json } }
    end

    def show
      user = User.find(params[:id])
      render json: { data: UserSerializer.new(user).as_json }
    end
  end
end
