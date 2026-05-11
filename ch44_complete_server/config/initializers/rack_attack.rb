# frozen_string_literal: true

class Rack::Attack
  # Throttle login attempts per IP — 5 per minute
  throttle("login/ip", limit: 5, period: 60.seconds) do |req|
    req.ip if req.path == "/v1/auth/login" && req.post?
  end

  # General API throttle — 300 per 5 minutes per IP
  throttle("api/ip", limit: 300, period: 5.minutes) do |req|
    req.ip
  end

  self.throttled_responder = lambda do |request|
    match_data  = request.env["rack.attack.match_data"]
    retry_after = match_data ? match_data[:period] : 60
    [
      429,
      { "Content-Type" => "application/json", "Retry-After" => retry_after.to_s },
      [{ error: "Rate limit exceeded", retry_after: retry_after }.to_json]
    ]
  end
end
