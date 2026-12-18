# == Route Map
#
#                  Prefix Verb URI Pattern                             Controller#Action
#                    root GET  /                                       customers#index
#        results_customer GET  /customers/:id/results(.:format)        customer_results#index
#  result_trends_customer GET  /customers/:id/result_trends(.:format)  customer_result_trends#index
#               customers GET  /customers(.:format)                    customers#index
#                customer GET  /customers/:id(.:format)                customers#show
#                  quotes GET  /quotes(.:format)                       quotes#index
#                   quote GET  /quotes/:attempt_id(.:format)           quotes#show
#     contract_review_job GET  /jobs/:id/contract_review(.:format)     jobs#contract_review
# microbiology_review_job GET  /jobs/:id/microbiology_review(.:format) jobs#microbiology_review
#                    jobs GET  /jobs(.:format)                         jobs#index
#                     job GET  /jobs/:id(.:format)                     jobs#show
#                invoices GET  /invoices(.:format)                     invoices#index
#                 invoice GET  /invoices/:id(.:format)                 invoices#show
#             pdf_invoice GET  /invoices/:id/pdf(.:format)             invoices#pdf
#               documents GET  /documents(.:format)                    documents#index
#           document_file GET  /documents/file(.:format)               documents#show
#      rails_health_check GET  /up(.:format)                           rails/health#show

Rails.application.routes.draw do
  root "customers#index"
  resources :customers, only: [ :index, :show ] do
    get :results, on: :member, to: "customer_results#index"
    get :result_trends, on: :member, to: "customer_result_trends#index"
  end
  resources :quotes, only: [ :index, :show ], param: :attempt_id
  resources :jobs, only: [ :index, :show ] do
    get :contract_review, on: :member
    get :microbiology_review, on: :member
  end
  resources :invoices, only: [ :index, :show ] do
    get :pdf, on: :member
  end
  get "documents", to: "documents#index", as: :documents
  get "documents/file", to: "documents#show", as: :document_file
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
