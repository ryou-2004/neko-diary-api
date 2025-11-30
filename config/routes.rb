Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API v1 routes
  namespace :api do
    namespace :v1 do
      # 認証関連
      post 'auth/signup', to: 'auth#signup'
      post 'auth/login', to: 'auth#login'
      post 'auth/logout', to: 'auth#logout'
      get 'auth/confirm_email', to: 'auth#confirm_email'
      post 'auth/resend_confirmation', to: 'auth#resend_confirmation'
      post 'auth/forgot_password', to: 'auth#forgot_password'
      post 'auth/reset_password', to: 'auth#reset_password'
      get 'auth/me', to: 'auth#me'
      get 'auth/member/:token', to: 'auth#member_access'
      post 'auth/member/upgrade', to: 'auth#upgrade_member'
      
      resources :homes do
        member do
          post 'invite', to: 'home_memberships#invite'
          post 'transfer_ownership', to: 'home_memberships#transfer_ownership'
        end
        resources :members, controller: 'home_memberships', only: [:index, :destroy] do
          member do
            put 'regenerate_token', to: 'home_memberships#regenerate_token'
          end
        end
      end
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
      resources :photos, only: [:index]
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
