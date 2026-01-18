# Unofficial Cloudflare Images Gem

[![Gem Version](https://img.shields.io/gem/v/unofficial-cloudflare-images.svg)](https://rubygems.org/gems/unofficial-cloudflare-images)

Unofficial gem to integrate Cloudflare Images with Rails Active Storage.
It behaves like a normal Active Storage service but stores files in Cloudflare Images and serves them via Cloudflare’s optimized CDN.

## About Cloudflare Images

[Cloudflare Images](https://www.cloudflare.com/en-in/developer-platform/products/cloudflare-images) is a service for storing, optimizing, and delivering images via Cloudflare’s global CDN.

With Cloudflare Images, you can:

- Store and manage images without maintaining your own servers.
- Automatically generate optimized, resized versions.
- Serve images quickly worldwide through Cloudflare’s CDN.

## Overview

This gem creates a custom Active Storage service, allowing you to:

- Upload images to Cloudflare Images.
- Generate optimized URLs with automatic transformations.
- Delete images automatically from Cloudflare Images when Active Storage blobs are destroyed.
- Direct upload from browser to Cloudflare Images.

## Installation

1. Add this line to your application's Gemfile:

```ruby
gem "unofficial-cloudflare-images"
```

2. And then execute:

```bash
$ bundle install
```

3. Add the following to your encrypted credentials file:

```yml
cloudflare_image:
  account_id: YOUR_ACCOUNT_ID
  token: YOUR_API_TOKEN
```

4. Mount the engine in your host `config/routes.rb` file:

```ruby
mount UnofficialCloudflareImages::Engine => "/unofficial_cloudflare_images"
```

### Storage Configuration

Configure Cloudflare Images as an Active Storage service in `config/storage.yml`:

```yml
cloudflare_image:
  service: CloudflareImage
```

## Usage

## Method 1: Client-side upload

Using the [unofficial-cloudflare-images-uploader](https://github.com/paulsojan/unofficial-cloudflare-images-uploader) npm package, you can upload images directly to Cloudflare Images from client side.

Here, your browser requests a signed upload URL from Rails, then uploads directly to Cloudflare. Once complete, it notifies Rails to create the Active Storage blob record.

## Method 2: Server-side upload

Upload images through your Rails application server.

- Upload an Image:

```ruby
file = File.open("path/to/image.png")

blob = ActiveStorage::Blob.create_and_upload!(
  io: file,
  filename: "image.png",
  content_type: "image/png",
  service_name: "cloudflare_image"
)
```

- Attach to a model:

```ruby
blob = ActiveStorage::Blob.find(id)
user.avatar.attach(blob)
```

- Get image URL:

```ruby
blob = ActiveStorage::Blob.find(id)
blob.url
```

- Download an image:

```ruby
blob = ActiveStorage::Blob.find(id)
blob.download
```

- Deleting an Image

```ruby
blob = ActiveStorage::Blob.find(id)
blob.destroy
```

## How It Works

This gem implements a custom Active Storage service by extending `ActiveStorage::Service`.

Key Components:

- [CloudflareImageService](https://github.com/paulsojan/unofficial-cloudflare-images-gem/blob/main/lib/active_storage/service/cloudflare_image_service.rb) - The custom Active Storage service class that implements the storage interface.
- [CloudflareImageUploaderService](https://github.com/paulsojan/unofficial-cloudflare-images-gem/blob/main/app/services/unofficial_cloudflare_images/cloudflare_image_uploader_service.rb) - Handles the logic to directly upload images Cloudflare API.
- [CloudflareImageDestroyService](https://github.com/paulsojan/unofficial-cloudflare-images-gem/blob/main/app/services/unofficial_cloudflare_images/cloudflare_image_destroy_service.rb) - Manages deletion of images from Cloudflare.
- [CloudflareImagesController](https://github.com/paulsojan/unofficial-cloudflare-images-gem/blob/main/app/controllers/unofficial_cloudflare_images/cloudflare_images_controller.rb) - Controller to generated signed upload url.
- [DirectUploadsController](https://github.com/paulsojan/unofficial-cloudflare-images-gem/blob/main/app/controllers/unofficial_cloudflare_images/direct_uploads_controller.rb) - Controller to create blob with the uploaded image.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/paulsojan/unofficial-cloudflare-images-gem.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
