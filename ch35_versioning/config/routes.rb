# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :v1 do
    resources :repositories, only: %i[index show]
  end
  namespace :v2 do
    resources :repositories, only: %i[index]
  end
  get "up" => "rails/health#show", as: :rails_health_check
end
