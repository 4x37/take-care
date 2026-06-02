Rails.application.routes.draw do
  devise_for :users

  resource :practices, only: [:new, :create, :edit, :update] do
    member do
      get :report
    end
  end

    root to: 'dashboard#index'

    resources :patients, only: [:show, :update, :index] do
    end

    resources :completed_procedures, only: [:index, :new, :create, :show, :destroy] do
      collection do
        post :bulk_import
      end
    end

    resources :call_with_outcomes, only: [:index, :show] do
      resources :follow_up, only: [:new, :create]
    end

    resources :follow_up, only: [:index, :show, :update]

end
