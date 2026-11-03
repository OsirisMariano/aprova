Rails.application.routes.draw do
  # Healthcheck
  get "up" => "rails/health#show", as: :rails_health_check
  get "health" => "health#show", as: :healthcheck
  get "health.json" => "health#show", format: :json

  # Autenticação do painel
  get "login" => "admin/sessions#new"
  post "login" => "admin/sessions#create"
  delete "logout" => "admin/sessions#destroy"

  # Área administrativa do tenant
  namespace :admin do
    root "dashboard#show"
    resource :settings, only: %i[show update]
    resources :outlets, only: %i[edit update] do
      resource :qr_code, only: %i[show] do
        get :download, on: :member
      end
    end
    resources :feedbacks, only: %i[index show update]
  end

  # Rota pública de avaliação (QR Code)
  get "r/:slug" => "public_reviews#show", as: :public_review
  post "r/:slug/rate" => "public_reviews#rate", as: :rate_public_review
  post "r/:slug/feedback" => "public_reviews#feedback", as: :feedback_public_review
  get "r/:slug/obrigado" => "public_reviews#thank_you", as: :thank_you_public_review
end
