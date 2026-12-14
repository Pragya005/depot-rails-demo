Rails.application.routes.draw do
  constraints(->(req) { req.user_agent.to_s !~ /Firefox/i }) do
  namespace :admin do
    get "reports", to: "reports#index"
    get "categories", to: "categories#index"
  end
  resources :support_requests, only: [ :index, :update ]
  resource :session
  resources :passwords, param: :token
  get "my-orders", to: "users#orders", as: "user_orders"
  get "my-items", to: "users#line_items", as: "user_line_items"
  resources :users
  resources :categories do
    get :products, path: "books", constraints: { category_id: /\d+/ }
  end
  get "categories/*invalid_path/books", to: redirect("/")
  scope "(:locale)" do
    resources :products, path: "books" do
      resources :ratings, only: [ :create ]
    end
    resources :line_items
    resources :carts
    resources :orders
  end
  end
  scope "(:locale)" do
    root "store#index", as: "store_index", via: :all
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
