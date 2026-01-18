require "test_helper"

module UnofficialCloudflareImagesGem
  class DestroyCloudflareImageJobTest < ActiveJob::TestCase
    setup do
      @blob = {
        "metadata" => { "id" => "img_123" }
      }
    end

    test "job is enqueued properly" do
      assert_enqueued_with(job: DestroyCloudflareImageJob, args: [ @blob ]) do
        DestroyCloudflareImageJob.perform_later(@blob)
      end
    end
  end
end
