# frozen_string_literal: true

class Rack::Attack
  # Allow internal requests
  safelist("allow-internal") do |req|
    req.get_header("HTTP_X_INTERNAL") == "true"
  end

  # Throttle: 5 requests per 10 seconds per IP
  throttle("req/ip", limit: 5, period: 10.seconds) do |req|
    req.ip unless req.get_header("HTTP_X_INTERNAL") == "true"
  end

  self.throttled_responder = lambda do |request|
    match_data  = request.env["rack.attack.match_data"]
    retry_after = match_data ? match_data[:period] : 60
    [
      429,
      {
        "Content-Type" => "application/json",
        "Retry-After"  => retry_after.to_s
      },
      [{ error: "Rate limit exceeded",
         retry_after: retry_after }.to_json]
    ]
  end
end
