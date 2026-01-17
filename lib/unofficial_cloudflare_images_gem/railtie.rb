module UnofficialCloudflareImagesGem
  class Railtie < Rails::Railtie
    initializer "unofficial_cloudflare_images_gem.active_storage" do
      ActiveSupport.on_load(:active_storage_blob) do
        before_destroy :delete_from_cloudflare, if: :cloudflare_image_service?

        private

        def cloudflare_image_service?
          service_name == "cloudflare_image"
        end

        def delete_from_cloudflare
          service.delete(key)
        end
      end
    end
  end
end
