Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API v1 routes
  namespace :api do
    namespace :v1 do
      resources :homes
      resources :users, only: %i[show update] do
        collection do
          get :current
          put :current, action: :update_current
        end
      end
      resources :cats do
        member do
          post :upload_profile_image
        end
      end
      resources :visits do
        member do
          post :upload_media
          delete 'media/:media_id', action: :delete_media, as: :delete_media
        end
      end
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
