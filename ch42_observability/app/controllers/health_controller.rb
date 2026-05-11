# frozen_string_literal: true

class HealthController < ApplicationController
  def index
    checks = {
      database:          database_healthy?,
      cache:             cache_healthy?,
      repositories_count: repositories_count
    }

    healthy = checks[:database] && checks[:cache]
    status  = healthy ? :ok : :service_unavailable

    render json: {
      status:  healthy ? "healthy" : "degraded",
      checks:  checks,
      version: Rails.version,
      time:    Time.current.iso8601
    }, status: status
  end

  private

  def database_healthy?
    ActiveRecord::Base.connection.execute("SELECT 1")
    true
  rescue StandardError
    false
  end

  def cache_healthy?
    Rails.cache.write("health_check", "ok")
    Rails.cache.read("health_check") == "ok"
  rescue StandardError
    false
  end

  def repositories_count
    Repository.count
  rescue StandardError
    -1
  end
end
