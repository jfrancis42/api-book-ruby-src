# frozen_string_literal: true

Rails.application.routes.draw do
  resources :users,        only: %i[index create show]
  resources :repositories, only: %i[index show create]
  get "boom",   to: "boom#index"
  get "health", to: "health#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
