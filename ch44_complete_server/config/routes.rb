# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :v1 do
    post "auth/login", to: "auth#login"
    get  "auth/me",    to: "auth#me"

    resources :users, only: %i[index show]

    resources :repositories do
      resources :issues, only: %i[index show create update destroy]
    end
  end

  get "health", to: "health#index"
  get "boom",   to: "boom#index"
  get "up",     to: "rails/health#show", as: :rails_health_check
end
