# frozen_string_literal: true

module V1
  class AuthController < ApplicationController
    skip_before_action :authenticate!, only: :login

    def login
      user = User.find_by(login: params[:login])
      unless user&.authenticate(params[:password])
        return render_error("Invalid credentials", status: :unauthorized)
      end

      token = TokenService.encode("user_id" => user.id)
      render json: { token: token, user: UserSerializer.new(user).as_json }
    end

    def me
      render json: { user: UserSerializer.new(current_user).as_json }
    end
  end
end
