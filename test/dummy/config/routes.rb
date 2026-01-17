Rails.application.routes.draw do
  mount UnofficialCloudflareImagesGem::Engine => "/unofficial_cloudflare_images_gem"
end
