require "rails_helper"

describe Filterable do
  describe ".allowed_filter?" do
    it "does not allow the official_level filter removed in 2.4.1" do
      expect(Debate.allowed_filter?("official_level", "1")).to be_falsey
    end

    it "allows the filters used by the custom application" do
      expect(Debate.allowed_filter?("date_range", "last_week")).to be true
      expect(Debate.allowed_filter?("tag", "economy")).to be true
      expect(Debate.allowed_filter?("geozone", "1")).to be true
      expect(Debate.allowed_filter?("id", "1")).to be true
      expect(Debate.allowed_filter?("goal", "1")).to be true
      expect(Debate.allowed_filter?("target", "1.1")).to be true
      expect(Debate.allowed_filter?("council", "Culture")).to be true
    end
  end

  describe ".filter_by" do
    it "ignores the official_level filter instead of raising" do
      debate = create(:debate)

      expect(Debate.filter_by({ "official_level" => "1" })).to include debate
    end
  end
end
