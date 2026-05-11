# frozen_string_literal: true

Rails.application.routes.draw do
  resources :repositories, only: %i[show] do
    member { post :upload_avatar }
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
