# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  get 'my_chats', to: 'chats#my_chats'
  get 'chat_archived_messages', to: 'chats#chat_archived_messages'
  get 'private_chat_archived_messages', to: 'private_chats#private_chat_archived_messages'

  resources :chats, except: :destroy
  resources :chat_users, except: %i[show edit]
  resources :messages, only: %i[show create destroy]
  resources :chat_invites, only: %i[create update destroy]
  resources :chat_banned_users, only: %i[index new create destroy]
  resources :private_chats, except: %i[new edit]
  resources :private_chat_messages, only: :create
  resources :deleted_chats, only: %i[create destroy]
  # Defines the root path route ("/")
  root 'main#index'

  authenticated :user do
    mount MissionControl::Jobs::Engine, at: '/jobs'
  end
end
