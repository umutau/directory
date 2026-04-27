Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Admin login/logout
  namespace :admin do
    root to: "dashboard#index"
    resources :categories, except: :show
    resources :places, only: %i[index edit update]
  end

  get  "admin/login",  to: "admin/sessions#new",     as: :admin_login
  post "admin/login",  to: "admin/sessions#create"
  delete "admin/logout", to: "admin/sessions#destroy", as: :admin_logout

  resources :places, only: %i[index new create]

  get "mcp", to: "mcp#index"

  # Defines the root path route ("/")
  root "places#index"
end
