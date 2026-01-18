require "test_helper"
require "ostruct"

module UnofficialCloudflareImagesGem
  class CloudflareImageDestroyServiceTest < ActiveSupport::TestCase
    def setup
      @blob = {
        "metadata" => {
          "id" => "img_12345"
        }
      }

      @service = CloudflareImageDestroyService.new(@blob)
    end

    test "successful delete returns response" do
      response = mock("HTTParty::Response")
      response.stubs(:success?).returns(true)

      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :account_id)
        .returns("account_123")

      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :token)
        .returns("token_abc")

      CloudflareImageDestroyService.expects(:delete).with(
        "/accounts/account_123/images/v1/img_12345",
        headers: {
          "Authorization" => "Bearer token_abc",
          "Content-Type"  => "application/json"
        }
      ).returns(response)

      result = @service.process

      assert_equal response, result
    end

    test "failed delete raises CloudflareDeleteError" do
      response = mock("HTTParty::Response")
      response.stubs(:success?).returns(false)
      response.stubs(:code).returns(404)
      response.stubs(:body).returns("Image not found")

      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :account_id)
        .returns("account_123")

      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :token)
        .returns("token_abc")

      CloudflareImageDestroyService.expects(:delete).returns(response)

      error = assert_raises(CloudflareImageDestroyService::CloudflareDeleteError) do
        @service.process
      end

      assert_match "Cloudflare image delete failed. (404)", error.message
      assert_match "Image not found", error.message
    end

    test "destroy_image builds correct delete request" do
      response = mock("HTTParty::Response")
      response.stubs(:success?).returns(true)

      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :account_id)
        .returns("my_account")

      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :token)
        .returns("my_token")

      CloudflareImageDestroyService.expects(:delete).with(
        "/accounts/my_account/images/v1/img_12345",
        headers: {
          "Authorization" => "Bearer my_token",
          "Content-Type"  => "application/json"
        }
      ).returns(response)

      @service.send(:destroy_image)
    end
  end
end
