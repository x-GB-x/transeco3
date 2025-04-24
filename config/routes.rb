# config/routes.rb
Rails.application.routes.draw do
  devise_for :users

  root to: 'home#index'

  resources :routes do
    resources :route_points
    resources :attendances, only: [:index]
  end

  resources :vehicles
  resources :attendances, only: [:create]

  get 'attendances/scan', to: 'attendances#scan', as: 'scan_attendances'
  get 'attendances/manual_entry', to: 'attendances#manual_entry', as: 'manual_entry_attendances'

  # Atualização de localização
  post 'location/update', to: 'location#update', as: 'location_update'
  get 'location/show', to: 'location#show', as: 'location_show'

  # Rotas administrativas
  namespace :admin do
    resources :users
    resources :reports, only: [:index] do
      collection do
        get 'attendance_report'
        get 'route_report'
      end
    end
  end
end
