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
  class Service::CloudFlareImageService < Service
    def initialize(**config)
      super
      @config = config
    end

    def url_for_direct_upload(key, **options)
      raise NotImplementedError, "Direct upload is not supported for Cloudflare Images service"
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

      return unless blob

      #create delete service
    end

    def open(*args, **options, &block)
      DownloaderExtension.new(self).open(*args, **options, &block)
    end

    private

      def delete_image_from_cloudflare(blob)
        account_id = Rails.application.secrets.cloudflare_image_account_id
        token = Rails.application.secrets.cloudflare_image_token_id
        image_id = blob.metadata["id"]
        url = URI.parse("https://api.cloudflare.com/client/v4/accounts/#{account_id}/images/v1/#{image_id}")

        request = Net::HTTP::Delete.new(url)
        request["Authorization"] = "Bearer #{token}"
        request["Content-Type"] = "application/json"

        Net::HTTP.start(url.hostname, url.port, use_ssl: true) { |http| http.request(request) }
      end

      def cloudflare_image_file(key)
        url = url(key)
        uri = URI.parse(url)

        response = Net::HTTP.get_response(uri)
        response.body
      end

      def stream_file(key)
        url = url(key)
        uri = URI.parse(url)

        Net::HTTP.get_response(uri) do |response|
          response.read_body do |chunk|
            yield chunk
          end
        end
      end
  end
end
