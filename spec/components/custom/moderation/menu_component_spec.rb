require "rails_helper"

describe Moderation::MenuComponent, controller: Moderation::BaseController do
  it "includes a link to the hidden documents" do
    render_inline Moderation::MenuComponent.new

    expect(page).to have_link "Hidden documents", href: "/moderation/documents"
    expect(page).to have_css "li:last-child", text: "Block users"
  end

  it "shows the legislation proposals link in valencian" do
    I18n.with_locale(:val) do
      render_inline Moderation::MenuComponent.new
    end

    expect(page).to have_link "Propostes legislatives"
  end
end
