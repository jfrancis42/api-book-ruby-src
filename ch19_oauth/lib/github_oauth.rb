# frozen_string_literal: true

require "faraday"

module GitHub
  class OAuthError       < StandardError; end
  class TokenExpiredError < OAuthError; end
  class AccessDeniedError < OAuthError; end

  class DeviceFlow
    DEVICE_CODE_URL =
      "https://github.com/login/device/code"
    TOKEN_URL =
      "https://github.com/login/oauth/access_token"

    def initialize(client_id:, scopes: [])
      @client_id = client_id
      @scopes    = scopes
      @conn      = Faraday.new do |f|
        f.request  :url_encoded
        f.response :json,
          parser_options: { symbolize_names: true }
        f.headers["Accept"]     = "application/json"
        f.headers["User-Agent"] = "ruby-on-the-wire/1.0"
      end
    end

    def request_codes
      resp = @conn.post(DEVICE_CODE_URL, {
        client_id: @client_id,
        scope:     @scopes.join(" ")
      })
      resp.body
    end

    def authorize
      codes    = request_codes
      interval = codes[:interval] || 5

      yield codes if block_given?

      poll_for_token(
        device_code: codes[:device_code],
        interval:    interval,
        expires_in:  codes[:expires_in] || 900
      )
    end

    def self.save_to_file(path:, client_id:, scopes: [])
      flow  = new(client_id: client_id, scopes: scopes)
      token = flow.authorize { |codes|
        # caller can handle display if needed
      }
      File.write(path, token)
      token
    end

    private

    def poll_for_token(device_code:, interval:, expires_in:)
      deadline = Time.now + expires_in

      loop do
        raise TokenExpiredError if Time.now > deadline
        sleep(interval)

        resp = @conn.post(TOKEN_URL, {
          client_id:   @client_id,
          device_code: device_code,
          grant_type:
            "urn:ietf:params:oauth:grant-type:device_code"
        })
        body = resp.body

        case body[:error]
        when nil
          return body[:access_token]
        when "authorization_pending"
          next
        when "slow_down"
          interval += 5
        when "expired_token"
          raise TokenExpiredError, "Device code expired"
        when "access_denied"
          raise AccessDeniedError, "User denied access"
        else
          raise OAuthError, body[:error_description]
        end
      end
    end
  end

  class TokenStore
    def initialize(
      path: File.expand_path("~/.github_token")
    )
      @path = path
    end

    def store(token)
      File.write(@path, token)
      File.chmod(0o600, @path)
    end

    def load
      return nil unless File.exist?(@path)
      content = File.read(@path).strip
      content.empty? ? nil : content
    end

    def clear
      File.delete(@path) if File.exist?(@path)
    end

    def expired?(max_age_days: 30)
      return true unless File.exist?(@path)
      mtime = File.mtime(@path)
      Time.now - mtime > max_age_days * 86_400
    end
  end
end
