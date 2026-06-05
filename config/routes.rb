Rails.application.routes.draw do
  devise_for :users

  resource :practices, only: [:new, :create, :edit, :update] do
    member do
      get :report
    end
  end

  root to: 'pages#landing'
  get '/dashboard', to: 'pages#home', as: :dashboard
  get '/history',   to: 'pages#history', as: :history

    resources :patients, only: [:show, :update, :index, :create] do
    end

    resources :completed_procedures, only: [:index, :new, :create, :show, :destroy] do
      member do
        post :call
      end
      collection do
        post :bulk_import
        post :confirm_all
        get  :today
      end
    end

    resources :call_with_outcomes, only: [:index, :show] do
      resources :follow_up, only: [:new, :create], controller: 'follow_ups'
        collection do
          get :escalations
        end
    end

    resources :follow_up, only: [:index, :show, :update], controller: 'follow_ups'

  # Twilio webhook endpoints — must be publicly accessible (ngrok in development)
  post "/twilio/twiml",      to: "webhooks/twilio#twiml",     as: :twilio_twiml
  get  "/twilio/tts/:id",    to: "webhooks/twilio#tts",       as: :twilio_tts
  post "/twilio/recording",  to: "webhooks/twilio#recording", as: :twilio_recording
  post "/twilio/status",     to: "webhooks/twilio#status",    as: :twilio_status

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

end
