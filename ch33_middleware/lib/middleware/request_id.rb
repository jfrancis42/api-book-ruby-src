# frozen_string_literal: true

class RequestId
  HEADER = "X-Request-Id"

  def initialize(app)
    @app = app
  end

  def call(env)
    request_id = env["HTTP_X_REQUEST_ID"] || SecureRandom.uuid
    env["action_dispatch.request_id"] = request_id

    status, headers, body = @app.call(env)
    headers[HEADER] = request_id
    [status, headers, body]
  end
end
