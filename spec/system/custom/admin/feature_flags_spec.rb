require "rails_helper"

describe "Admin feature flags", :admin do
  scenario "Keeps collapsed menu sections after updating a feature" do
    visit admin_settings_path
    click_link "Features"

    within "#side_menu" do
      expect(page).to have_css "button[aria-expanded='true']", exact_text: "Settings"
      expect(page).to have_css "button[aria-expanded='false']", exact_text: "Messages to users"
      expect(page).not_to have_link "Newsletters"

      click_button "Messages to users"

      expect(page).to have_link "Newsletters"
    end

    within "tr", text: "Twitter registration" do
      click_button "Yes"
      expect(page).to have_button "No"
    end

    within "#side_menu" do
      expect(page).to have_css "button[aria-expanded='true']", exact_text: "Settings"
      expect(page).to have_css "button[aria-expanded='false']", exact_text: "Messages to users"
      expect(page).not_to have_link "Newsletters"

      click_button "Messages to users"

      expect(page).to have_link "Newsletters"
    end
  end

  scenario "Lists the GDPR features" do
    visit admin_settings_path
    click_link "Features"

    expect(page).to have_css "tr", text: "Consent for embedded videos"
    expect(page).to have_css "tr", text: "Warning for external links"
  end
end
