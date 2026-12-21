require "rails_helper"

describe "Admin comments filters", :admin do
  let!(:debate_comment) { create(:comment, body: "Comment on a debate") }
  let!(:proposal_comment) { create(:proposal_comment, body: "Comment on a proposal") }

  let(:process) { create(:legislation_process, title: "Normative process") }
  let!(:question_comment) do
    create(:comment, body: "Comment on a question",
                     commentable: create(:legislation_question, process: process, title: "A question"))
  end

  scenario "Shows the participatory action of each comment" do
    visit admin_comments_path

    within "#comment_#{question_comment.id}" do
      expect(page).to have_content "Normative process"
      expect(page).to have_content "Process question"
      expect(page).to have_link "A question"
    end

    within("#comment_#{debate_comment.id}") { expect(page).to have_content "Debates" }
  end

  scenario "Filters by type and updates the total" do
    visit admin_comments_path
    expect(page).to have_content "3 comments"

    select "Citizen proposal", from: "Comment type"
    click_button "Filter"

    expect(page).to have_content "Comment on a proposal"
    expect(page).not_to have_content "Comment on a debate"
    expect(page).to have_content "1 comment"
  end

  scenario "Filters by participatory action" do
    visit admin_comments_path

    select "Normative process", from: "Participatory action"
    click_button "Filter"

    expect(page).to have_content "Comment on a question"
    expect(page).not_to have_content "Comment on a debate"
    expect(page).to have_select "Participatory action", selected: "Normative process"
  end

  scenario "Filters by date range" do
    debate_comment.update_columns(created_at: Time.zone.local(2026, 1, 10, 12))
    proposal_comment.update_columns(created_at: Time.zone.local(2026, 3, 10, 12))
    question_comment.update_columns(created_at: Time.zone.local(2026, 5, 10, 12))

    visit admin_comments_path
    fill_in "From", with: Date.new(2026, 2, 1)
    fill_in "To", with: Date.new(2026, 4, 1)
    click_button "Filter"

    expect(page).to have_content "Comment on a proposal"
    expect(page).not_to have_content "Comment on a debate"
    expect(page).not_to have_content "Comment on a question"
  end

  scenario "Combines filters and clears them" do
    visit admin_comments_path

    select "Debate", from: "Comment type"
    select "Normative process", from: "Participatory action"
    click_button "Filter"

    expect(page).to have_content "There are no comments."

    click_link "Clear filters"

    expect(page).to have_content "3 comments"
  end

  scenario "The download link keeps the applied filters" do
    visit admin_comments_path(type: "Proposal")

    expect(page).to have_link "Download Excel", href: admin_comments_path(type: "Proposal", format: :xlsx)
  end
end
