require "image_processing/mini_magick"

class Sibu::ImageUploader < Shrine
  VECTOR_MIME_TYPES = %w[image/svg+xml].freeze

  plugin :validation_helpers
  plugin :default_url

  Attacher.validate do
    validate_mime_type %w[image/jpeg image/png image/gif image/webp image/avif image/svg+xml]
  end

  Attacher.derivatives do |original|
    next {} if VECTOR_MIME_TYPES.include?(file.mime_type)

    magick = ImageProcessing::MiniMagick.source(original).loader(page: 0).auto_orient.strip
    Sibu::ImageUploader.sizes.transform_values { |max| magick.resize_to_limit(max, max).call }
  end

  Attacher.default_url do |derivative: nil, **|
    file&.url if derivative
  end

  def self.sizes
    Rails.application.config.sibu[:images].slice(:large, :medium, :small)
  end

  def generate_location(io, record: nil, derivative: nil, metadata: {}, **)
    folder = derivative ? "resized" : "originals"
    source_name = record&.file&.original_filename || metadata["filename"] || "image"
    basename = File.basename(source_name, ".*").parameterize.presence || "image"
    extension = File.extname(source_name).downcase.presence || ".#{extension_from(io, metadata)}"
    name = [basename, derivative, SecureRandom.hex(8)].compact.join("-") + extension

    [record&.user_id, folder, name].compact.join("/")
  end

  private

  def extension_from(io, metadata)
    Marcel::Magic.new(metadata["mime_type"].to_s).extensions.first || "bin"
  end
end
