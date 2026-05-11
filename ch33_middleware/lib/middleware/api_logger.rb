# frozen_string_literal: true

class ApiLogger
  def initialize(app)
    @app = app
  end

  def call(env)
    started = Time.now
    status, headers, body = @app.call(env)
    duration = ((Time.now - started) * 1000).round(2)

    method = env["REQUEST_METHOD"]
    path   = env["PATH_INFO"]
    Rails.logger.info("[API] #{method} #{path} → #{status} (#{duration}ms)")

    [status, headers, body]
  end
end
