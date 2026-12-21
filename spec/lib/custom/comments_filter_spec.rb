require "rails_helper"

describe CommentsFilter do
  def filter(params = {})
    CommentsFilter.new(params).comments
  end

  let!(:debate_comment) { create(:comment, created_at: Time.zone.local(2026, 1, 10, 12)) }
  let!(:proposal_comment) { create(:proposal_comment, created_at: Time.zone.local(2026, 2, 10, 12)) }

  let(:process) { create(:legislation_process) }
  let(:question) { create(:legislation_question, process: process) }
  let(:draft_version) { create(:legislation_draft_version, process: process) }
  let(:annotation) { create(:legislation_annotation, draft_version: draft_version) }
  let(:process_proposal) { create(:legislation_proposal, process: process) }

  let!(:question_comment) { create(:comment, commentable: question) }
  let!(:annotation_comment) { annotation.comments.first }
  let!(:process_proposal_comment) { create(:comment, commentable: process_proposal) }
  let!(:other_process_comment) { create(:legislation_question_comment) }

  describe "without filters" do
    it "returns every comment, newest first" do
      expect(filter.size).to eq 6
      expect(filter.first).to eq other_process_comment
    end

    it "ignores blank values" do
      expect(filter(type: "", process: "", from: "", to: "").size).to eq 6
    end
  end

  describe "type" do
    it "filters by commentable type" do
      expect(filter(type: "Debate")).to eq [debate_comment]
      expect(filter(type: "Proposal")).to eq [proposal_comment]
      expect(filter(type: "Legislation::Annotation")).to eq [annotation_comment]
    end

    it "ignores unknown types" do
      expect(filter(type: "User").size).to eq 6
    end
  end

  describe "process" do
    it "returns comments on questions, annotations and proposals of a legislation process" do
      result = filter(process: "Legislation::Process:#{process.id}")

      expect(result).to match_array [question_comment, annotation_comment, process_proposal_comment]
    end

    it "returns comments on investments of a budget" do
      investment = create(:budget_investment)
      comment = create(:comment, commentable: investment)

      expect(filter(process: "Budget:#{investment.budget_id}")).to eq [comment]
    end

    it "returns comments on debates and citizen proposals, which do not depend on a process" do
      expect(filter(process: "Debate")).to eq [debate_comment]
      expect(filter(process: "Proposal")).to eq [proposal_comment]
    end

    it "ignores malformed values" do
      expect(filter(process: "nonsense:1").size).to eq 6
    end
  end

  describe "commentable" do
    it "filters by the commented content" do
      expect(filter(commentable_type: "Legislation::Question", commentable_id: question.id.to_s))
        .to eq [question_comment]
      expect(filter(commentable_type: "Debate", commentable_id: debate_comment.commentable_id))
        .to eq [debate_comment]
    end

    it "does not mix up different types with the same id" do
      expect(filter(commentable_type: "Proposal", commentable_id: debate_comment.commentable_id)).to be_empty
    end

    it "ignores the content filter if the type or the id are missing or invalid" do
      expect(filter(commentable_id: question.id).size).to eq 6
      expect(filter(commentable_type: "User", commentable_id: 1).size).to eq 6
      expect(filter(commentable_type: "Debate", commentable_id: "abc").size).to eq 6
    end
  end

  describe "dates" do
    it "filters from a date, inclusive" do
      expect(filter(from: "2026-02-10", type: "Proposal")).to eq [proposal_comment]
      expect(filter(from: "2026-02-11", type: "Proposal")).to be_empty
    end

    it "filters until a date, inclusive of the whole day" do
      expect(filter(to: "2026-01-10", type: "Debate")).to eq [debate_comment]
      expect(filter(to: "2026-01-09", type: "Debate")).to be_empty
    end

    it "ignores invalid dates" do
      expect(filter(from: "not a date", to: "31/31/2026").size).to eq 6
    end
  end

  it "combines filters" do
    result = filter(type: "Legislation::Question", process: "Legislation::Process:#{process.id}")

    expect(result).to eq [question_comment]
  end

  describe ".process_options" do
    it "lists legislation processes, budgets, debates and proposals" do
      budget = create(:budget)

      values = CommentsFilter.process_options.flat_map { |_group, options| options.map(&:last) }

      expect(values).to include("Legislation::Process:#{process.id}", "Budget:#{budget.id}",
                                "Debate", "Proposal")
    end
  end

  describe ".type_options" do
    it "lists every commentable type with a readable name" do
      types = CommentsFilter.type_options.map(&:last)

      expect(types).to match_array Comment::COMMENTABLE_TYPES
    end
  end
end
