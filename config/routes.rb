Rails.application.routes.draw do
  devise_for :users

  resource :practices, only: [:new, :create, :edit, :update] do
    member do
      get :report
    end
  end

  root to: 'pages#landing'
  get '/dashboard', to: 'pages#home', as: :dashboard

    resources :patients, only: [:show, :update, :index] do
    end

    resources :completed_procedures, only: [:index, :new, :create, :show, :destroy] do
      collection do
        post :bulk_import
        post :confirm_all
      end
    end

    resources :call_with_outcomes, only: [:index, :show] do
      resources :follow_up, only: [:new, :create], controller: 'follow_ups'
        collection do
          get :escalations
        end
    end

    resources :follow_up, only: [:index, :show, :update], controller: 'follow_ups'

end
