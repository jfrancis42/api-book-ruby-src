# frozen_string_literal: true

Rails.application.routes.draw do
  get "health", to: "health#index"
  get "zen",    to: "zen#index"

  # Rails built-in health check
  get "up" => "rails/health#show", as: :rails_health_check
end
