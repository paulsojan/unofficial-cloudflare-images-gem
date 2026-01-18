require_relative "./service/cloudflare_image_service"

begin
  require "active_storage"
rescue LoadError
  puts "Add gem activestorage to use this service"
end
