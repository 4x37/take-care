Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations" }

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
        post :confirm_one
      end
      collection do
        post :bulk_import
        post :confirm_all
        post :cancel_all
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
  post "/twilio/twiml",            to: "webhooks/twilio#twiml",              as: :twilio_twiml
  post "/twilio/confirmed",        to: "webhooks/twilio#confirmed",          as: :twilio_confirmed
  post "/twilio/instructions_ack", to: "webhooks/twilio#instructions_ack",   as: :twilio_instructions_ack
  post "/twilio/pain_gather",      to: "webhooks/twilio#pain_gather",        as: :twilio_pain_gather
  post "/twilio/pain_score",       to: "webhooks/twilio#pain_score",         as: :twilio_pain_score
  post "/twilio/swelling_gather",  to: "webhooks/twilio#swelling_gather",    as: :twilio_swelling_gather
  post "/twilio/swelling",         to: "webhooks/twilio#swelling",           as: :twilio_swelling
  post "/twilio/bleeding_gather",  to: "webhooks/twilio#bleeding_gather",    as: :twilio_bleeding_gather
  post "/twilio/bleeding",         to: "webhooks/twilio#bleeding",           as: :twilio_bleeding
  post "/twilio/medication_gather",to: "webhooks/twilio#medication_gather",  as: :twilio_medication_gather
  post "/twilio/medication",       to: "webhooks/twilio#medication",         as: :twilio_medication
  post "/twilio/chat_gather",      to: "webhooks/twilio#chat_gather",        as: :twilio_chat_gather
  post "/twilio/open_response",    to: "webhooks/twilio#open_response",      as: :twilio_open_response
  post "/twilio/chat",             to: "webhooks/twilio#chat",               as: :twilio_chat
  post "/twilio/status",           to: "webhooks/twilio#status",             as: :twilio_status

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

end
