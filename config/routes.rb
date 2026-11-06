Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  get "health" => "health#show", as: :healthcheck
  get "health.json" => "health#show", format: :json

  # Área administrativa do tenant
  get "login" => "admin/sessions#new"
  post "login" => "admin/sessions#create"
  delete "logout" => "admin/sessions#destroy"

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

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
