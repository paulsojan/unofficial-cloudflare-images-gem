module UnofficialCloudflareImages
  class DirectUploadsController < ActiveStorage::DirectUploadsController
    def create
      blob = ActiveStorage::Blob.create_before_direct_upload!(**blob_params)
      render json: direct_upload_json(blob)
    rescue StandardError => e
      render json: {
        error: "Failed to create blob",
        details: e.message
      }, status: :internal_server_error
    end

    private

    def blob_params
      params
        .require(:blob)
        .permit(:filename, :byte_size, :checksum, :service_name, :content_type, metadata: {}).to_h.symbolize_keys
    end
  end
end
