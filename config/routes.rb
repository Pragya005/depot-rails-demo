Rails.application.routes.draw do
  scope "(:locale)", locale: /#{I18n.available_locales.join("|")}/ do
    constraints(->(req) { req.user_agent.to_s !~ /Firefox/i }) do
      namespace :admin do
        get "reports", to: "reports#index"
        get "categories", to: "categories#index"
      end
      resources :passwords, param: :token
      constraints(id: /\d+/) do
        resources :support_requests, only: [ :index, :update ]
        resource :session
        resources :users
        resources :products, path: "books" do
          resources :ratings, only: [ :create ], constraints: { product_id: /\d+/ }
        end
        resources :line_items
        resources :carts
        resources :orders
        resources :categories do
          get :products, path: "books", constraints: { category_id: /\d+/ }
        end
      end
      get "categories/*invalid_path/books", to: redirect("/")
      get "my-orders", to: "users#orders", as: "user_orders"
      get "my-items", to: "users#line_items", as: "user_line_items"
    end
    root "store#index", as: "store_index", via: :all
  end

  get "up" => "rails/health#show", as: :rails_health_check
  constraints(->(req) { req.path !~ /\A\/rails(?:\/|\z)/ }) do
    match "*invalid_path", to: "application#not_found", via: :all
  end

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
