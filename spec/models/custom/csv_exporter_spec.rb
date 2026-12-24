require "rails_helper"

describe CsvExporter do
  describe "comment reading order" do
    # Debate::Exporter and Proposal::Exporter are overridden in app/models/custom
    # with a CSV format that doesn't include comments.
    let(:exporter_class) { Budget::Investment::Exporter }
    let(:resource) { create(:budget_investment) }

    it "orders comments in tree order instead of global chronological order" do
      first_root = create(:comment, commentable: resource,
                                    body: "First thread",
                                    created_at: Time.zone.local(2026, 6, 1, 15, 0, 0))
      second_root = create(:comment, commentable: resource,
                                     body: "Second thread",
                                     created_at: Time.zone.local(2026, 6, 1, 15, 5, 0))
      reply = create(:comment, commentable: resource,
                               body: "Reply to first",
                               parent_id: first_root.id,
                               created_at: Time.zone.local(2026, 6, 1, 15, 10, 0))
      second_reply = create(:comment, commentable: resource,
                                      body: "Another reply to first",
                                      parent_id: first_root.id,
                                      created_at: Time.zone.local(2026, 6, 1, 15, 11, 0))
      nested_reply = create(:comment, commentable: resource,
                                      body: "Reply to first reply",
                                      parent_id: reply.id,
                                      created_at: Time.zone.local(2026, 6, 1, 15, 15, 0))

      csv = exporter_class.new([resource]).to_csv
      rows = CSV.parse(csv, headers: true)

      expect(rows.by_col["Comment Content"]).to eq [
        first_root.body,
        reply.body,
        nested_reply.body,
        second_reply.body,
        second_root.body
      ]
    end
  end
end
