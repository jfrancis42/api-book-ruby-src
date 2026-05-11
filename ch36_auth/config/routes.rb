# frozen_string_literal: true

Rails.application.routes.draw do
  post "auth/login", to: "auth#login"
  get  "auth/me",    to: "auth#me"
  resources :repositories, only: %i[index]

  get "up" => "rails/health#show", as: :rails_health_check
end
