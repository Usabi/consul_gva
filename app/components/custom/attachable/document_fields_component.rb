# Documents have their own template (drag handle, position and consultation flag),
# everything else is inherited from the upstream component
class Attachable::DocumentFieldsComponent < Attachable::FieldsComponent
  attr_reader :consult_document

  def initialize(f, consult_document:, **)
    super(f, **)
    @consult_document = consult_document
  end

  private

    def process_document?
      attachable.documentable_type == "Legislation::Process"
    end

    def direct_upload_path
      direct_uploads_path("direct_upload[resource_type]": resource_type,
                          "direct_upload[resource_id]": resource_id,
                          "direct_upload[resource_relation]": relation_name,
                          "direct_upload[consult_document]": consult_document.presence)
    end
end
