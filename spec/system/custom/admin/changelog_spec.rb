require "rails_helper"

describe "Admin changelog", :admin do
  scenario "lists releases with their base version, groups and changes" do
    visit admin_changelog_path

    within ".changelog-content" do
      expect(page).to have_css "section.changelog-version", count: 6
      expect(page).to have_css "h4", count: 26
      expect(page).to have_css "li", count: 132
      expect(page).to have_css "h3", text: "Release 2025.10 (October 2025)"
      expect(page).to have_css "p", text: "Based on: Consul Democracy 2.3.1 (issue/8435-ruby-3.3.8)"
      expect(page).to have_css "h4", text: "Features"
      expect(page).to have_css "li", text: "Add attached_documents tab in users public activity"
      expect(page).to have_css "h3", text: "Earlier versions"
      expect(page).to have_content "For information about releases prior to 2023"
    end
  end
end
