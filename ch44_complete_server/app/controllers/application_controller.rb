# frozen_string_literal: true

class ApplicationController < ActionController::API
  # rescue_from is LIFO: register most generic first,
  # most specific last so specific handlers win.
  rescue_from StandardError do |e|
    Rails.logger.error("Unhandled: #{e.class}: #{e.message}")
    render_error("Internal server error",
                 status: :internal_server_error)
  end

  rescue_from ActiveRecord::RecordNotFound do |e|
    render_error(e.message, status: :not_found)
  end

  rescue_from ActionController::ParameterMissing do |e|
    render_error(e.message, status: :bad_request)
  end

  def render_error(message, status:, details: nil)
    body = { error: message }
    body[:details] = details if details
    render json: body, status: status
  end
end
