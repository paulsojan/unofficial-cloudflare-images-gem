ActiveSupport.on_load(:active_storage_blob) do
  before_destroy :delete_from_cloudflare, if: :cloudflare_image_service?

  private

    def cloudflare_image_service?
      self.service_name == "cloudflare_image"
    end

    def delete_from_cloudflare
      service.delete(key)
    end
end
