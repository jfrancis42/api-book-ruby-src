# frozen_string_literal: true

module V1
  class ApplicationController < ActionController::API
    before_action :authenticate!

    # LIFO — most specific last
    rescue_from StandardError do |e|
      Rails.logger.error("#{e.class}: #{e.message}")
      render_error("Internal server error", status: :internal_server_error)
    end

    rescue_from ActiveRecord::RecordNotFound do |e|
      render_error(e.message, status: :not_found)
    end

    rescue_from ActionController::ParameterMissing do |e|
      render_error(e.message, status: :bad_request)
    end

    private

    def authenticate!
      header = request.headers["Authorization"]
      token  = header&.split(" ")&.last
      unless token
        return render_error("Missing token", status: :unauthorized)
      end

      payload       = TokenService.decode(token)
      @current_user = User.find(payload["user_id"])
    rescue JWT::DecodeError => e
      render_error("Invalid token: #{e.message}", status: :unauthorized)
    end

    def current_user
      @current_user
    end

    def render_error(message, status:, details: nil)
      body = { error: message }
      body[:details] = details if details
      render json: body, status: status
    end
  end
end
