# frozen_string_literal: true

module UnofficialCloudflareImagesGem
  class DirectUploadsController < ActiveStorage::DirectUploadsController
    def create
      blob = ActiveStorage::Blob.create_before_direct_upload!(**blob_params)
      render json: direct_upload_json(blob)
    end

    private

    def blob_params
      params
        .require(:blob)
        .permit(:filename, :byte_size, :checksum, :service_name, :content_type, metadata: {}).to_h.symbolize_keys
    end
  end
end
