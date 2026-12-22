require "rails_helper"

describe Budget::Investment do
  let(:budget) { create(:budget, :selecting) }
  let(:heading) { create(:budget_heading, budget: budget) }
  let(:user) { create(:user, :level_two) }

  describe "#register_selection" do
    it "does not exceed the votes limit when supporting two investments at the same time", :race_condition do
      Setting["max_votes_per_budget_per_user"] = 1
      investments = create_list(:budget_investment, 2, heading: heading)

      investments.map do |investment|
        Thread.new { investment.register_selection(User.find(user.id)) }
      end.each(&:join)

      expect(Vote.where(voter: user, votable: investments).count).to eq 1
    end
  end

  describe "#register_selection_vote_and_unvote" do
    it "does not create two votes when calling the method twice at the same time", :race_condition do
      investment = create(:budget_investment, heading: heading)

      2.times.map do
        Thread.new { investment.register_selection_vote_and_unvote(User.find(user.id), "no") }
      end.each(&:join)

      expect(Vote.where(voter: user, votable: investment).count).to eq 1
    end
  end
end
