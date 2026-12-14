module Sibu
  class Document < ApplicationRecord
    include DocumentUploader::Attachment(:file, cache: :documents_cache, store: :documents_store)
    extend Sibu::UserConcern

    validates_presence_of :file

    def file_name
      file&.original_filename
    end
  end
end
