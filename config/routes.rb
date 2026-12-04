Rails.application.routes.draw do
  root "books#index"

  get    "signup", to: "users#new"
  post   "signup", to: "users#create"
  get    "login",  to: "sessions#new"
  post   "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  resources :books do
    resources :reviews, only: :create
  end

  resource :cart, only: :show, controller: "cart" do
    post   "add/:book_id",    to: "cart#add",    as: :add
    patch  "update/:book_id", to: "cart#update", as: :update
    delete "remove/:book_id", to: "cart#remove", as: :remove
    delete "clear",           to: "cart#clear",  as: :clear
  end

  resources :orders, only: %i[index new create show] do
    member { patch :cancel }
  end

  post   "promo", to: "promo#apply",   as: :apply_promo
  delete "promo", to: "promo#destroy", as: :remove_promo

  namespace :admin do
    root "dashboard#index"
    resources :books, only: :index
    resources :orders, only: %i[index show update destroy]
    resources :promo_codes, except: :show
    resources :reviews, only: %i[index update destroy]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
