require "rails_helper"

describe "Admin comments" do
  let(:admin) { create(:administrator) }

  def xlsx_rows(body)
    Zip::File.open_buffer(StringIO.new(body)) do |zip|
      shared = if zip.find_entry("xl/sharedStrings.xml")
                 Nokogiri::XML(zip.read("xl/sharedStrings.xml")).remove_namespaces!
                         .xpath("//si").map(&:text)
               else
                 []
               end
      sheet = Nokogiri::XML(zip.read("xl/worksheets/sheet1.xml")).remove_namespaces!

      return sheet.xpath("//sheetData/row").map do |row|
        row.xpath("c").map do |cell|
          value = cell.at_xpath("v")&.text
          cell["t"] == "s" ? shared[value.to_i] : (value || cell.xpath("is/t").text)
        end
      end
    end
  end

  before { sign_in admin.user }

  describe "GET /admin/comments" do
    let!(:debate_comment) { create(:comment, body: "Comment on a debate") }
    let!(:proposal_comment) { create(:proposal_comment, body: "Comment on a proposal") }

    it "lists every comment without filters" do
      get admin_comments_path

      expect(response.body).to include "Comment on a debate"
      expect(response.body).to include "Comment on a proposal"
    end

    it "filters by type" do
      get admin_comments_path(type: "Proposal")

      expect(response.body).to include "Comment on a proposal"
      expect(response.body).not_to include "Comment on a debate"
    end

    it "filters by participatory action" do
      process = create(:legislation_process, title: "Normative process")
      question = create(:legislation_question, process: process)
      create(:comment, commentable: question, body: "Comment on a question")

      get admin_comments_path(process: "Legislation::Process:#{process.id}")

      expect(response.body).to include "Comment on a question"
      expect(response.body).not_to include "Comment on a debate"
    end

    it "filters by date range" do
      debate_comment.update_columns(created_at: Time.zone.local(2026, 1, 10, 12))
      proposal_comment.update_columns(created_at: Time.zone.local(2026, 3, 10, 12))

      get admin_comments_path(from: "2026-03-01", to: "2026-03-31")

      expect(response.body).to include "Comment on a proposal"
      expect(response.body).not_to include "Comment on a debate"
    end

    it "shows the participatory action of each comment" do
      process = create(:legislation_process, title: "Normative process")
      create(:comment, commentable: create(:legislation_question, process: process))

      get admin_comments_path

      expect(response.body).to include "Normative process"
    end

    it "lists every kind of commentable content" do
      create(:comment, commentable: create(:legislation_annotation))
      create(:comment, commentable: create(:topic_with_community))
      create(:comment, commentable: create(:poll))

      get admin_comments_path

      expect(response).to have_http_status(:ok)
    end

    it "marks hidden content without a link" do
      debate = create(:debate, title: "Hidden debate title")
      create(:comment, commentable: debate)
      debate.hide

      get admin_comments_path

      expect(response.body).to include "Hidden debate title"
      expect(response.body).to include "Hidden content"
    end

    it "shows the filtered total" do
      get admin_comments_path(type: "Debate")

      expect(response.body).to include "1 comment"
    end

    it "is not available for regular users" do
      sign_in create(:user)

      get admin_comments_path

      expect(response).not_to have_http_status(:ok)
    end
  end

  describe "GET /admin/comments.xlsx" do
    it "returns an Excel file" do
      create(:comment)

      get admin_comments_path(format: :xlsx)

      expect(response).to have_http_status(:ok)
      expect(response.content_type).to include "spreadsheetml"
      expect(response.headers["Content-Disposition"]).to include ".xlsx"
    end

    it "has the translated headers and one row per comment with all the columns" do
      process = create(:legislation_process, title: "Normative process")
      question = create(:legislation_question, process: process, title: "A question")
      comment = create(:comment, commentable: question, body: "Full comment text",
                                 user: create(:user, username: "maria"),
                                 created_at: Time.zone.local(2026, 5, 4, 10, 30))
      create(:user).tap { |user| comment.vote_by(voter: user, vote: "yes") }
      comment.reload

      url = legislation_process_question_url(process, question, anchor: "comment_#{comment.id}")

      get admin_comments_path(format: :xlsx)
      rows = xlsx_rows(response.body)

      expect(rows.first).to eq %w[ID Comment Author Date Type Participatory\ action Title Link
                                  Positive\ supports Negative\ supports]
      expect(rows.second).to eq [comment.id.to_s, "Full comment text", "maria", "2026-05-04 10:30",
                                 "Process question", "Normative process", "A question",
                                 url, "1", "0"]
    end

    it "includes every comment matching the filters, not only the visible page" do
      create_list(:comment, 30, commentable: create(:debate))
      create(:proposal_comment)

      get admin_comments_path(format: :xlsx, type: "Debate")

      expect(xlsx_rows(response.body).size).to eq 31
    end

    it "includes only the comments of one content when asked for it" do
      debate = create(:debate)
      comment = create(:comment, commentable: debate, body: "On this debate")
      create(:comment, body: "On another debate")

      get admin_comments_path(format: :xlsx, commentable_type: "Debate", commentable_id: debate.id)
      rows = xlsx_rows(response.body)

      expect(rows.size).to eq 2
      expect(rows.second.first).to eq comment.id.to_s
    end

    it "includes all the comments when no filter is applied" do
      create_list(:comment, 30)

      get admin_comments_path(format: :xlsx)

      expect(xlsx_rows(response.body).size).to eq 31
    end

    it "builds a link for every kind of commentable content" do
      annotation = create(:legislation_annotation)
      comments = [create(:comment, commentable: create(:debate)),
                  create(:comment, commentable: create(:proposal)),
                  create(:comment, commentable: create(:budget_investment)),
                  create(:comment, commentable: create(:poll)),
                  create(:comment, commentable: create(:topic_with_community)),
                  create(:comment, commentable: create(:topic_with_investment_community)),
                  create(:comment, commentable: create(:legislation_question)),
                  create(:comment, commentable: create(:legislation_proposal)),
                  annotation.comments.first]

      get admin_comments_path(format: :xlsx)
      rows = xlsx_rows(response.body).drop(1)

      expect(rows.size).to eq comments.size
      expect(rows.map { |row| row[7] }).to all(match(%r{\Ahttp://.+#comment_\d+\z}))
    end

    it "leaves the link empty when the commented content is hidden" do
      debate = create(:debate)
      create(:comment, commentable: debate)
      debate.hide

      get admin_comments_path(format: :xlsx)

      expect(xlsx_rows(response.body).second[7]).to be_blank
    end

    it "does not interpret comments as formulas" do
      create(:comment, body: "=SUM(1+1)")

      get admin_comments_path(format: :xlsx)

      expect(xlsx_rows(response.body).second[1]).to eq "=SUM(1+1)"
    end

    it "is not available for regular users" do
      sign_in create(:user)

      get admin_comments_path(format: :xlsx)

      expect(response).not_to have_http_status(:ok)
    end
  end
end
