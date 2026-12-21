require "rails_helper"

describe Shared::CommentsComponent, controller: DebatesController do
  let(:debate) { create(:debate) }
  let(:comment_tree) { CommentTree.new(debate, 1, "most_voted") }
  let(:component) { Shared::CommentsComponent.new(debate, comment_tree) }
  let(:export_link) { "Download comments in Excel" }

  before do
    create(:comment, commentable: debate)
    vc_test_controller.instance_variable_set(:@valid_orders, %w[confidence_score newest oldest])
    vc_test_controller.instance_variable_set(:@current_order, "confidence_score")
  end

  def render_inline(*)
    with_request_url("/debates/#{debate.id}") { super }
  end

  def export_href
    Rails.application.routes.url_helpers.admin_comments_path(
      format: :xlsx, commentable_type: "Debate", commentable_id: debate.id
    )
  end

  it "shows the export button to administrators" do
    sign_in(create(:administrator).user)

    render_inline component

    expect(page).to have_link export_link, href: export_href
  end

  it "shows the export button to legislators, budget managers and supporters" do
    [create(:legislator), create(:budget_manager), create(:supporter)].each do |role|
      sign_in(role.user)

      render_inline Shared::CommentsComponent.new(debate, comment_tree)

      expect(page).to have_link export_link, href: export_href
    end
  end

  it "does not show the export button to regular users" do
    sign_in(create(:user))

    render_inline component

    expect(page).not_to have_link export_link
  end

  it "does not show the export button to moderators" do
    sign_in(create(:moderator).user)

    render_inline component

    expect(page).not_to have_link export_link
  end

  it "does not show the export button to anonymous visitors" do
    render_inline component

    expect(page).not_to have_link export_link
  end
end
