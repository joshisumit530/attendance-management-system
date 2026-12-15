Rails.application.routes.draw do
  root "dashboard#show"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  resources :users, except: :show

  resources :attendances, except: :show do
    collection do
      get :bulk
      post :bulk, action: :bulk_save
    end
  end

  # /reports, /reports.csv, /reports.pdf
  get "reports", to: "reports#index"

  resource :password, only: %i[edit update]

  get "up" => "rails/health#show", as: :rails_health_check
end
