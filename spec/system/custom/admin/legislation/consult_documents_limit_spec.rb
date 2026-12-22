require "rails_helper"

describe "Consult documents limit in legislation processes", :admin do
  let(:process) { create(:legislation_process) }
  let(:max) { Legislation::Process.max_documents_allowed }
  let(:add_link) { "#new_document_link-consult-document" }
  let(:notice) { "#max-documents-notice-consult-document" }

  def create_consult_documents(count)
    create_list(:document, count, documentable: process, consult_document: true)
  end

  scenario "Allows adding documents again after removing one" do
    create_consult_documents(max)

    visit edit_admin_legislation_process_path(process)

    expect(page).to have_css notice
    expect(page).not_to have_css add_link

    within "#nested-documents-consult-document" do
      click_link "Remove document", match: :first
    end

    expect(page).to have_css add_link
    expect(page).not_to have_css notice
  end

  scenario "Hides the add link when the limit is reached" do
    create_consult_documents(max - 1)

    visit edit_admin_legislation_process_path(process)
    find(add_link).click

    expect(page).to have_css "#nested-documents-consult-document .document-fields", count: max
    expect(page).not_to have_css add_link
  end
end
