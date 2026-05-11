# frozen_string_literal: true

class UsersController < ApplicationController
  def index
    render json: User.all.map { |u|
      { id: u.id, login: u.login, email: u.email }
    }
  end

  def show
    user = User.find(params[:id])
    render json: { id: user.id, login: user.login, email: user.email }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Not found" }, status: :not_found
  end

  def create
    user = User.new(user_params)
    if user.save
      render json: { id: user.id, login: user.login, email: user.email },
             status: :created,
             location: user_url(user)
    else
      render json: {
               error:   "Validation failed",
               details: user.errors.to_hash
             },
             status: :unprocessable_entity
    end
  end

  def update
    user = User.find(params[:id])
    if user.update(user_params)
      render json: { id: user.id, login: user.login, email: user.email }
    else
      render json: {
               error:   "Validation failed",
               details: user.errors.to_hash
             },
             status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Not found" }, status: :not_found
  end

  private

  def user_params
    params.require(:user).permit(:login, :email)
  end
end
