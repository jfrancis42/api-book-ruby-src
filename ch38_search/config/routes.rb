# frozen_string_literal: true

Rails.application.routes.draw do
  resources :repositories, only: %i[index]
  namespace :search do
    resources :repositories, only: %i[index]
  end
  get "up" => "rails/health#show", as: :rails_health_check
end
