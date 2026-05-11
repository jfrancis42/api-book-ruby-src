# frozen_string_literal: true

class ApplicationController < ActionController::API
  rescue_from ActionController::ParameterMissing do |e|
    render json: { error: e.message }, status: :bad_request
  end

  # Render a standardized error response.
  def render_error(message, status:)
    render json: { error: message },
           status: status
  end
end
