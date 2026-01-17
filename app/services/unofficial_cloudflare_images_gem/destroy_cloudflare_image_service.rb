module UnofficialCloudflareImagesGem
  class DestroyCloudflareImageService
    include HTTParty
    base_uri "https://api.cloudflare.com/client/v4"

    class CloudflareDeleteError < StandardError; end

    attr_reader :blob

    def initialize(blob)
      @blob = blob
    end

    def process
      response = destroy_image

      unless response.success?
        raise CloudflareDeleteError,
              "Cloudflare image delete failed. (#{response.code}): #{response.body}"
      end

      response
    end

    private

    def destroy_image
      account_id = Rails.application.credentials.dig(:cloudflare_image, :account_id)
      token      = Rails.application.credentials.dig(:cloudflare_image, :token)
      image_id   = blob["metadata"]["id"]

      self.class.delete(
        "/accounts/#{account_id}/images/v1/#{image_id}",
        headers: {
          "Authorization" => "Bearer #{token}",
          "Content-Type"  => "application/json"
        }
      )
    end
  end
end
