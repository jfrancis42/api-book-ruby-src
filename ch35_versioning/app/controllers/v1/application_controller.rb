# frozen_string_literal: true

module V1
  class ApplicationController < ActionController::API
    before_action :add_deprecation_header

    def render_error(message, status:)
      render json: { error: message }, status: status
    end

    private

    def add_deprecation_header
      response.set_header("Deprecation", "true")
      response.set_header("Sunset",
        (Time.now + 180.days).httpdate)
    end
  end
end
