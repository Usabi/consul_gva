require "rails_helper"

describe "Direct uploads" do
  let(:user) { create(:administrator).user }
  let(:process) { create(:legislation_process) }

  before { sign_in(user) }

  def upload_document(extra_params = {})
    post direct_uploads_path, params: {
      direct_upload: {
        resource_type: "Legislation::Process",
        resource_id: process.id,
        resource_relation: "documents"
      }.merge(extra_params),
      attachment: fixture_file_upload("empty.pdf", "application/pdf")
    }, headers: { "Accept" => "application/json" }
  end

  def consult_document_field
    content = response.parsed_body["content"]

    Nokogiri::HTML.fragment(content).at_css("input[name$='[consult_document]']")
  end

  it "keeps a consultation document flagged as such after uploading it" do
    upload_document(consult_document: "true")

    expect(response).to be_successful
    expect(consult_document_field["value"]).to eq "true"
  end

  it "does not flag other process documents as consultation documents" do
    upload_document

    expect(response).to be_successful
    expect(consult_document_field["value"]).to eq "false"
  end
end
