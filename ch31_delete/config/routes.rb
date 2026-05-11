# frozen_string_literal: true

Rails.application.routes.draw do
  resources :users,        only: %i[index create show destroy]
  resources :repositories, only: %i[index show create destroy]

  get "up" => "rails/health#show", as: :rails_health_check
end
