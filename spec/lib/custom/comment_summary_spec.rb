require "rails_helper"

describe CommentSummary do
  def summary(comment)
    CommentSummary.new(comment)
  end

  let(:process) { create(:legislation_process, title: "Ley de participación") }

  it "describes a comment on a draft annotation" do
    draft_version = create(:legislation_draft_version, process: process, title: "Borrador 1")
    annotation = create(:legislation_annotation, draft_version: draft_version, quote: "ipsum")
    summary = summary(create(:comment, commentable: annotation))

    expect(summary.type).to eq I18n.t("admin.comments.types.legislation_annotation")
    expect(summary.process_name).to eq "Ley de participación"
    expect(summary.title).to eq "Borrador 1 - «ipsum»"
  end

  it "describes a comment on a process question" do
    question = create(:legislation_question, process: process, title: "¿Qué opina?")
    summary = summary(create(:comment, commentable: question))

    expect(summary.type).to eq I18n.t("admin.comments.types.legislation_question")
    expect(summary.process_name).to eq "Ley de participación"
    expect(summary.title).to eq "¿Qué opina?"
  end

  it "describes a comment on a process proposal" do
    proposal = create(:legislation_proposal, process: process, title: "Propuesta de ley")
    summary = summary(create(:comment, commentable: proposal))

    expect(summary.type).to eq I18n.t("admin.comments.types.legislation_proposal")
    expect(summary.process_name).to eq "Ley de participación"
    expect(summary.title).to eq "Propuesta de ley"
  end

  it "describes a comment on a participatory budget project" do
    budget = create(:budget, name: "Presupuestos 2026")
    investment = create(:budget_investment, budget: budget, title: "Un parque")
    summary = summary(create(:comment, commentable: investment))

    expect(summary.type).to eq I18n.t("admin.comments.types.budget_investment")
    expect(summary.process_name).to eq "Presupuestos 2026"
    expect(summary.title).to eq "Un parque"
  end

  it "describes a comment on a debate, which does not depend on a process" do
    summary = summary(create(:comment, commentable: create(:debate, title: "Debate sobre transporte")))

    expect(summary.type).to eq I18n.t("admin.comments.types.debate")
    expect(summary.process_name).to eq I18n.t("admin.comments.filter.debates")
    expect(summary.title).to eq "Debate sobre transporte"
  end

  it "describes a comment on a citizen proposal, which does not depend on a process" do
    summary = summary(create(:comment, commentable: create(:proposal, title: "Más bibliotecas")))

    expect(summary.type).to eq I18n.t("admin.comments.types.proposal")
    expect(summary.process_name).to eq I18n.t("admin.comments.filter.proposals")
    expect(summary.title).to eq "Más bibliotecas"
  end

  it "describes a comment on a poll" do
    summary = summary(create(:comment, commentable: create(:poll, name: "Consulta")))

    expect(summary.type).to eq I18n.t("admin.comments.types.poll")
    expect(summary.process_name).to eq "Consulta"
    expect(summary.title).to eq "Consulta"
  end

  it "describes a comment on a community topic using the action of its proposal or project" do
    proposal_topic = create(:topic_with_community, title: "Tema 1")
    investment_topic = create(:topic_with_investment_community, title: "Tema 2")

    proposal_summary = summary(create(:comment, commentable: proposal_topic))
    investment_summary = summary(create(:comment, commentable: investment_topic))

    expect(proposal_summary.process_name).to eq I18n.t("admin.comments.filter.proposals")
    expect(proposal_summary.title).to eq "Tema 1"
    expect(investment_summary.process_name).to eq investment_topic.community.investment.budget.name
    expect(investment_summary.title).to eq "Tema 2"
  end

  it "exposes the public author name and the votes" do
    comment = create(:comment, user: create(:user, username: "maria"))
    2.times { create(:user).tap { |user| comment.vote_by(voter: user, vote: "yes") } }
    create(:user).tap { |user| comment.vote_by(voter: user, vote: "no") }
    comment.reload

    summary = summary(comment)

    expect(summary.author).to eq "maria"
    expect(summary.votes_up).to eq 2
    expect(summary.votes_down).to eq 1
  end

  it "has no link for hidden content" do
    debate = create(:debate)
    comment = create(:comment, commentable: debate)
    debate.hide

    expect(summary(comment.reload).linkable?).to be false
    expect(summary(create(:comment)).linkable?).to be true
  end
end
