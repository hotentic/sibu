require "shrine"
require "shrine/storage/file_system"

Shrine.storages = {
  cache: Shrine::Storage::FileSystem.new(Rails.public_path, prefix: "uploads/cache"),
  store: Shrine::Storage::FileSystem.new(Rails.public_path, prefix: "uploads/store"),
  documents_cache: Shrine::Storage::FileSystem.new(Rails.public_path, prefix: "documents/cache"),
  documents_store: Shrine::Storage::FileSystem.new(Rails.public_path, prefix: "documents/store")
}

Shrine.plugin :activerecord
Shrine.plugin :validation
Shrine.plugin :determine_mime_type, analyzer: :marcel
Shrine.plugin :derivatives, create_on_promote: true
Shrine.plugin :cached_attachment_data
