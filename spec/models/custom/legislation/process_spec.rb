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
end
