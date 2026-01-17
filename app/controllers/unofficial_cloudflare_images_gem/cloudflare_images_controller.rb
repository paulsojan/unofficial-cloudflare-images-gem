module UnofficialCloudflareImagesGem
  class CloudflareImagesController < ApplicationController
    include HTTParty
    base_uri "https://api.cloudflare.com/client/v4"

    def create
      response = create_direct_upload_request

      if response.success?
        render json: response.parsed_response
      else
        render json: {
          error: "Upload failed",
          message: response.parsed_response
        }, status: response.code
      end
    rescue StandardError => e
      Rails.logger.error("Cloudflare upload error: #{e.message}")
      render json: { error: e.message }, status: :internal_server_error
    end

    private

    def create_direct_upload_request
      account_id = Rails.application.credentials.dig(:cloudflare_image, :account_id)
      token = Rails.application.credentials.dig(:cloudflare_image, :token)

      self.class.post(
        "/accounts/#{account_id}/images/v2/direct_upload",
        headers: {
          "Authorization" => "Bearer #{token}"
        },
        timeout: 10
      )
    end
  end
end
