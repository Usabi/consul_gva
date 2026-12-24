require "rails_helper"

describe "Admin debates", :admin do
  context "Selecting csv", :no_js do
    scenario "Downloading CSV file" do
      debate = create(:debate, title: "Should Pluto be a planet?",
                               created_at: Time.zone.local(2026, 6, 1, 14, 56, 10))

      visit admin_debates_path
      click_link "Download current selection"

      expect(page.response_headers["Content-Disposition"]).to match(/filename="debates.csv"/)
      author = debate.author.username

      expect(page.body).to include "#{debate.id},Should Pluto be a planet?,#{author},0,01/06/2026"
    end

    scenario "Downloading CSV file with applied filter" do
      create(:debate, title: "Should Pluto be a planet?")
      create(:debate, title: "Best approach for public transport")

      visit admin_debates_path
      fill_in "title_or_id", with: "Pluto"
      click_button "Filter"

      expect(page).to have_content "Should Pluto be a planet?"
      expect(page).not_to have_content "Best approach for public transport"

      click_link "Download current selection"

      expect(page.body).to include "Should Pluto be a planet?"
      expect(page.body).not_to include "Best approach for public transport"
    end
  end
end
