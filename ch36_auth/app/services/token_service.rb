# frozen_string_literal: true

class TokenService
  SECRET    = Rails.application.secret_key_base
  ALGORITHM = "HS256"
  TTL       = 24 * 60 * 60  # 24 hours

  def self.encode(payload)
    payload = payload.merge(exp: Time.now.to_i + TTL)
    JWT.encode(payload, SECRET, ALGORITHM)
  end

  def self.decode(token)
    JWT.decode(token, SECRET, true, algorithm: ALGORITHM).first
  rescue JWT::DecodeError => e
    raise JWT::DecodeError, e.message
  end
end
