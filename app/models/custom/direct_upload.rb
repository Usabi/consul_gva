load Rails.root.join("app", "models", "direct_upload.rb")

class DirectUpload
  attr_accessor :consult_document

  # The fields are rendered again after the upload, so the built document needs the flag
  module ConsultDocument
    def initialize(attributes = {})
      super
      relation.consult_document = consult_document.present? if relation.is_a?(Document)
    end
  end

  prepend ConsultDocument
end
