class Sibu::DocumentUploader < Shrine
  plugin :validation_helpers

  Attacher.validate do
    max_size_in_mb = Rails.application.config.sibu[:max_doc_size] || 10
    validate_max_size max_size_in_mb * 1024 * 1024, message: "est trop volumineux (#{max_size_in_mb}Mo maximum)"
  end

  def generate_location(io, metadata: {}, **)
    source_name = metadata["filename"] || "document"
    basename = File.basename(source_name, ".*").parameterize.presence || "document"
    "#{basename}-#{SecureRandom.hex(8)}#{File.extname(source_name).downcase}"
  end
end
