Rails.application.routes.draw do
  mount UnofficialCloudflareImages::Engine => "/unofficial_cloudflare_images"
end
