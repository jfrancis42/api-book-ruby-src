# frozen_string_literal: true

Rails.application.configure do
  config.lograge.enabled                  = true
  config.lograge.formatter                = Lograge::Formatters::Json.new
  config.lograge.base_controller_class    = "ActionController::API"

  config.lograge.custom_options = lambda do |event|
    {
      request_id: event.payload.dig(:headers, "X-Request-Id"),
      user_id:    event.payload[:user_id]
    }.compact
  end
end
