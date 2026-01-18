require "multipart/post"

module UnofficialCloudflareImagesGem
  class CloudflareImageUploaderService
    class UploadError < StandardError; end

    attr_reader :io, :blob

    def initialize(io, blob)
      @io = io
      @blob = blob
    end

    def upload
      response = HTTParty.post(
        upload_url,
        headers: headers,
        body: build_upload_body
      )
      handle_response(response)
      update_blob(response)
    end

    private

    def upload_url
      account_id = Rails.application.credentials.dig(:cloudflare_image, :account_id)
      "https://api.cloudflare.com/client/v4/accounts/#{account_id}/images/v1"
    end

    def headers
      api_token = Rails.application.credentials.dig(:cloudflare_image, :token)
      {
        "Authorization" => "Bearer #{api_token}"
      }
    end

    def build_upload_body
      mime_type = blob.content_type.to_s

      upload_io =
        if io.respond_to?(:read)
          UploadIO.new(io, mime_type, blob.filename.to_s)
        else
          UploadIO.new(StringIO.new(io), mime_type, filename)
        end
      {
        file: upload_io
      }
    end

    def update_blob(response)
      blob.update!(
        metadata: blob.metadata.merge(
          {
            **response["result"],
            url: response["result"]["variants"][0],
            isCropped: false
          })
      )
    end

    def handle_response(response)
      unless response.success?
        error_message = parse_error_message(response)
        raise UploadError, "Cloudflare upload failed (#{response.code}): #{error_message}"
      end

      JSON.parse(response.body)
    end

    def parse_error_message(response)
      body = JSON.parse(response.body) rescue {}
      if body["errors"]&.any?
        body["errors"].map { |e| e["message"] }.join(", ")
      else
        response.body
      end
    end
  end
end
