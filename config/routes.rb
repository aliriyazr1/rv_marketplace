Rails.application.routes.draw do

  # Swagger UI at /api-docs (interactive API documentation)
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html 
  # Listings: full CRUD at /listings
  resources :listings, only: [:index, :show, :create, :update, :destroy] do
    resources :bookings, only: [:create] # Bookings create nested under listings since it requires knowing the listing
    resources :messages, only: [:create, :index] # Messages nested because they belong to a specific listing
  end

  # Bookings index and custom actions at the top level.
  # Confirm and reject are PATCH actions on a specific booking:
  # Member actions because they operate on one specific booking (by id),
  # not the collection of all bookings.
  resources :bookings , only: [:index] do
    member do
      patch "confirm"
      patch "reject"
    end
  end

  # Authentication routes
  post 'auth/register', to: 'auth#register'
  post 'auth/login', to: 'auth#login'

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
