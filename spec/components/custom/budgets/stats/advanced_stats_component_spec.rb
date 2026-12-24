require "rails_helper"

describe Budgets::Stats::AdvancedStatsComponent do
  context "budget with headings" do
    let(:budget) { create(:budget, :finished, advanced_stats_enabled: true) }
    let(:heading) { create(:budget_heading, budget: budget, name: "Software development") }
    before { create(:budget_investment, heading: heading) }

    it "renders a table with headings with the custom column names" do
      stats = Budget::Stats.new(budget)

      render_inline Budgets::Stats::AdvancedStatsComponent.new(stats)

      expect(page).to have_table with_rows: [{ "District" => "Software development",
                                               "Proposalssent" => "1" }]
    end
  end
end
