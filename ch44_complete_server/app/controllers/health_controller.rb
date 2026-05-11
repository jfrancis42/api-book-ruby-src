# frozen_string_literal: true

# HealthController does not require authentication
class HealthController < ActionController::API
  def index
    render json: {
      status:  "healthy",
      version: Rails.version,
      time:    Time.current.iso8601
    }
  end
end
