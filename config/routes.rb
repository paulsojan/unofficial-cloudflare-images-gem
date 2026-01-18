UnofficialCloudflareImagesGem::Engine.routes.draw do
  defaults format: :json do
    resources :cloudflare_images, only: [ :index, :create ]
    resources :direct_uploads, only: [ :create ]
  end
end
