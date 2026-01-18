require "test_helper"
require "stringio"
require "ostruct"

module UnofficialCloudflareImagesGem
  class CloudflareImageUploaderServiceTest < ActiveSupport::TestCase
    def setup
      @file = StringIO.new("dummy image content")
      @filename = "test.png"

      @blob = OpenStruct.new(
        content_type: "image/png",
        filename: @filename,
        metadata: {},
      )

      def @blob.update!(attrs)
        @updated_attrs = attrs
      end

      @service = CloudflareImageUploaderService.new(@file, @blob)
    end

    test "successful upload updates blob metadata" do
      response_body = {
        "success" => true,
        "result" => {
          "id" => "abc123",
          "filename" => "test.png",
          "variants" => [
            "https://imagedelivery.net/xyz/test.png"
          ]
        }
      }.to_json

      response = mock("HTTParty::Response")
      response.stubs(:success?).returns(true)
      response.stubs(:body).returns(response_body)
      response.stubs(:[]).with("result").returns(JSON.parse(response_body)["result"])

      HTTParty.expects(:post).returns(response)

      @service.upload

      updated_metadata = @blob.instance_variable_get(:@updated_attrs)[:metadata]

      assert_equal "abc123", updated_metadata["id"]
      assert_equal "https://imagedelivery.net/xyz/test.png", updated_metadata[:url]
      assert_equal false, updated_metadata[:isCropped]
    end

    test "upload failure raises UploadError with parsed error message" do
      error_body = {
        "success" => false,
        "errors" => [
          { "message" => "Invalid API token" }
        ]
      }.to_json

      response = mock("HTTParty::Response")
      response.stubs(:success?).returns(false)
      response.stubs(:code).returns(401)
      response.stubs(:body).returns(error_body)

      HTTParty.expects(:post).returns(response)

      error = assert_raises(CloudflareImageUploaderService::UploadError) do
        @service.upload
      end

      assert_match "Cloudflare upload failed (401)", error.message
      assert_match "Invalid API token", error.message
    end

    test "build_upload_body returns multipart file payload" do
      body = @service.send(:build_upload_body)

      assert body.key?(:file)
      assert_kind_of UploadIO, body[:file]
    end

    test "headers include authorization token" do
      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :token)
        .returns("fake-token")

      headers = @service.send(:headers)

      assert_equal "Bearer fake-token", headers["Authorization"]
    end

    test "upload_url builds correct cloudflare endpoint" do
      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :account_id)
        .returns("account_123")

      url = @service.send(:upload_url)

      assert_equal(
        "https://api.cloudflare.com/client/v4/accounts/account_123/images/v1",
        url
      )
    end
  end
end
