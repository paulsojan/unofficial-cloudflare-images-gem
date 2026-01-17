module UnofficialCloudflareImagesGem
  class DestroyCloudflareImageJob < ApplicationJob
    def perform(blob)
      service = UnofficialCloudflareImagesGem::DestroyCloudflareImageService.new(blob)
      service.process
    end
  end
end
