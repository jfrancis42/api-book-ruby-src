# frozen_string_literal: true

class AuthController < ApplicationController
  skip_before_action :authenticate!, only: :login

  def login
    user = User.find_by(login: params[:login])
    if user&.authenticate(params[:password])
      token = TokenService.encode(user_id: user.id)
      render json: { token: token, expires_in: TokenService::TTL }
    else
      render json: { error: "Invalid credentials" }, status: :unauthorized
    end
  end

  def me
    render json: { id: current_user.id, login: current_user.login }
  end
end
