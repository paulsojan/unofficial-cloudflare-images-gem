require "active_storage/service"

class DownloaderExtension < ::ActiveStorage::Downloader
  def open(key, checksum:, name: "ActiveStorage-", tmpdir: nil, **options)
    open_tempfile(name, tmpdir) do |file|
      download key, file
      yield file
    end
  end
end

module ActiveStorage
  class Service::CloudflareImageService < Service
    def initialize(**config)
      super
      @config = config
    end

    def upload(key, io, checksum: nil, content_type: nil, disposition: nil, filename: nil, custom_metadata: {}, **)
      instrument :upload, key: key do
        blob = ActiveStorage::Blob.find_by_key(key)
        service = UnofficialCloudflareImagesGem::CloudflareImageUploaderService.new(io, blob)
        service.upload
      end
    end

    def url_for_direct_upload(key, **options)
      Rails.logger.warn("Direct upload is not supported for Cloudflare Images service")
    end

    def url(key, filename: nil, content_type: "", **options)
      blob = ActiveStorage::Blob.find_by_key(key)
      blob.metadata[:url]
    end

    def download(key, &block)
      if block_given?
        instrument(:stream_file, key:) do
          stream_file(key, &block)
        end
      else
        instrument(:download, key:) do
          cloudflare_image_file(key)
        end
      end
    end

    def download_chunk(key, range)
      raise NotImplementedError, "Chunk download is not implemented for Cloudflare Images service"
    end

    def delete_prefixed(prefix)
      raise NotImplementedError, "Prefix deletion is not supported for Cloudflare Images service"
    end

    def delete(key)
      blob = ActiveStorage::Blob.find_by_key(key)

      nil unless blob

      UnofficialCloudflareImagesGem::DestroyCloudflareImageJob.perform_later(blob.as_json)
    end

    def open(*args, **options, &block)
      DownloaderExtension.new(self).open(*args, **options, &block)
    end

    private

      def cloudflare_image_file(key)
        image_url = url(key)

        response = HTTParty.get(image_url, stream_body: false)

        unless response.success?
          raise "Failed to download Cloudflare image (#{response.code})"
        end

        response.body
      end

      def stream_file(key)
        image_url = url(key)

        HTTParty.get(image_url, stream_body: true) do |fragment|
          yield fragment
        end
      end
  end
end
