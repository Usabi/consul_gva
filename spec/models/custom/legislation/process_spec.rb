require "rails_helper"

describe Legislation::Process do
  describe "#searchable_values" do
    it "includes the username of the author" do
      user = create(:user, username: "Jane")
      process = create(:legislation_process, user: user)

      expect(process.searchable_values).to include("Jane" => "B")
    end

    it "only includes the translated values when there is no author" do
      process = create(:legislation_process, user: nil)

      expect(process.searchable_values).to include(process.title => "A")
      expect(process.searchable_values.values).not_to include("B")
    end
  end

  describe ".search_by_title_or_id" do
    let!(:process) { create(:legislation_process, title: "Water plan", user: nil) }

    it "finds processes without an author by title" do
      expect(Legislation::Process.search_by_title_or_id("Water")).to eq([process])
    end

    it "finds processes without an author by id" do
      expect(Legislation::Process.search_by_title_or_id(process.id.to_s)).to eq([process])
    end
  end
end
