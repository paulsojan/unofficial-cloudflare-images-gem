require "test_helper"

module UnofficialCloudflareImagesGem
  class CloudflareImagesControllerTest < ActionDispatch::IntegrationTest
    setup do
      @controller = CloudflareImagesController.new

      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :account_id)
        .returns("account_123")

      Rails.application.credentials.stubs(:dig)
        .with(:cloudflare_image, :token)
        .returns("token_abc")
    end

    test "create returns success response" do
      response_body = {
        "result" => {
          "id" => "img_123",
          "uploadURL" => "https://imagedelivery.net/upload"
        },
        "success" => true
      }.to_json

      mock_response = mock("HTTParty::Response")
      mock_response.stubs(:success?).returns(true)
      mock_response.stubs(:parsed_response).returns(JSON.parse(response_body))

      CloudflareImagesController.expects(:post).returns(mock_response)

      post "/unofficial_cloudflare_images_gem/cloudflare_images"

      assert_response :success
      body = JSON.parse(response.body)
      assert_equal "img_123", body["result"]["id"]
      assert_equal "https://imagedelivery.net/upload", body["result"]["uploadURL"]
    end

    test "create returns error response when Cloudflare fails" do
      error_body = {
        "success" => false,
        "errors" => [ { "message" => "Invalid token" } ]
      }.to_json

      mock_response = mock("HTTParty::Response")
      mock_response.stubs(:success?).returns(false)
      mock_response.stubs(:parsed_response).returns(JSON.parse(error_body))
      mock_response.stubs(:code).returns(401)

      CloudflareImagesController.expects(:post).returns(mock_response)

      post "/unofficial_cloudflare_images_gem/cloudflare_images"

      assert_response 401
      body = JSON.parse(response.body)
      assert_equal "Upload failed", body["error"]
      assert_equal JSON.parse(error_body), body["message"]
    end

    test "create handles unexpected exceptions" do
      CloudflareImagesController.expects(:post).raises(StandardError.new("Network error"))

      post "/unofficial_cloudflare_images_gem/cloudflare_images"

      assert_response :internal_server_error
      body = JSON.parse(response.body)
      assert_equal "Network error", body["error"]
    end
  end
end
