# frozen_string_literal: true

class ApplicationController < ActionController::API
  # Render a standardized error response.
  def render_error(message, status:)
    render json: { error: message },
           status: status
  end

  # Parse the request body as JSON.
  # ActionController::API does this automatically
  # when Content-Type is application/json.
  def json_params
    params.permit!
  end
end
