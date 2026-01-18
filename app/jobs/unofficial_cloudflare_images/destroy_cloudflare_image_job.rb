module UnofficialCloudflareImages
  class DestroyCloudflareImageJob < ApplicationJob
    def perform(blob)
      service = UnofficialCloudflareImages::CloudflareImageDestroyService.new(blob)
      service.process
    end
  end
end
