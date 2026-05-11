# frozen_string_literal: true

class ApplicationController < ActionController::API
  rescue_from ActionController::ParameterMissing do |e|
    render json: { error: e.message }, status: :bad_request
  end

  def render_error(message, status:, details: nil)
    body = { error: message }
    body[:details] = details if details
    render json: body, status: status
  end

  def render_resource(obj, status: :ok)
    render json: { data: obj }, status: status
  end

  def render_collection(collection, meta: {})
    render json: { data: collection, meta: meta }
  end
end
