
class Documents::NestedComponent < ApplicationComponent; end
load Rails.root.join("app", "components", "documents", "nested_component.rb")

class Documents::NestedComponent
  attr_reader :f, :consult_document

  def initialize(f, consult_document = false)
    @f = f
    @consult_document = consult_document
  end

  # Filtered in memory so documents not saved yet survive a failed form submission
  def listed_documents
    documents = f.object.documents.select { |document| !!document.consult_document == !!consult_document }

    documents.sort_by { |document| [document.position ? 0 : 1, document.position.to_i] }
  end

  def max_documents_allowed?
    documentable.documents.where(consult_document: consult_document).count >= max_documents_allowed
  end
end
