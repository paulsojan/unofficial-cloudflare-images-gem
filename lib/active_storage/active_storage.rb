begin
  require "active_storage"
rescue LoadError
  puts "Add gem activestorage to use this service"
end
require_relative "./service/cloudflare_image_service"
