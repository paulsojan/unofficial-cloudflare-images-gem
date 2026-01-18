module UnofficialCloudflareImagesGem
  class DestroyCloudflareImageJob < ApplicationJob
    def perform(blob)
      service = UnofficialCloudflareImagesGem::CloudflareImageDestroyService.new(blob)
      service.process
    end
  end
end
