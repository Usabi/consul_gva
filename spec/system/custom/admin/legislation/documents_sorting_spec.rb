require "rails_helper"

describe "Sorting legislation process documents", :admin do
  scenario "Saves the order set by dragging the documents" do
    process = create(:legislation_process)
    first = create(:document, documentable: process, title: "First", position: 1)
    second = create(:document, documentable: process, title: "Second", position: 2)

    visit edit_admin_legislation_process_path(process)

    within "#nested-documents" do
      find(".document-fields:nth-of-type(2) .drag-handle, .direct-upload:nth-of-type(2) .drag-handle",
           match: :first).drag_to(find(".drag-handle", match: :first))
    end

    click_button "Save changes"

    expect(page).to have_content "Process updated successfully"
    expect([second.reload.position, first.reload.position]).to eq [1, 2]
  end
end
