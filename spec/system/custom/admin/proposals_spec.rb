require "rails_helper"

describe "Admin proposals", :admin do

  context "Index" do
    scenario "Search" do
      create(:proposal, title: "Make Pluto a planet again")
      create(:proposal, title: "Build a monument to honour CONSUL developers")

      visit admin_root_path
      within("#side_menu") { click_link "Proposals" }

      expect(page).to have_content "Make Pluto a planet again"
      expect(page).to have_content "Build a monument"

      fill_in "title_or_id", with: "Pluto"
      click_button "Filter"

      expect(page).to have_content "Make Pluto a planet again"
      expect(page).not_to have_content "Build a monument"
    end
  end

  context "Selecting csv", :no_js do
    scenario "Downloading CSV file" do
      proposal = create(:proposal, title: "Make Pluto a planet again",
                                   created_at: Time.zone.local(2026, 6, 1, 14, 56, 10))

      visit admin_proposals_path
      click_link "Download current selection"

      expect(page.response_headers["Content-Disposition"]).to match(/filename="proposals.csv"/)
      author = proposal.author.username

      expect(page.body).to include "#{proposal.id},Make Pluto a planet again,#{author},0,0,01/06/2026"
    end

    scenario "Downloading CSV file with applied filter" do
      create(:proposal, title: "Make Pluto a planet again")
      create(:proposal, title: "Build a monument to honour CONSUL developers")

      visit admin_proposals_path
      fill_in "title_or_id", with: "Pluto"
      click_button "Filter"

      expect(page).to have_content "Make Pluto a planet again"
      expect(page).not_to have_content "Build a monument"

      click_link "Download current selection"

      expect(page.body).to include "Make Pluto a planet again"
      expect(page.body).not_to include "Build a monument"
    end
  end
end
