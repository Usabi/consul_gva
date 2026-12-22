require "rails_helper"

describe "Admin bulletins" do
  before { sign_in(create(:administrator).user) }

  let!(:debate) { create(:debate) }
  let!(:proposal) { create(:proposal) }
  let!(:past_process) { create(:legislation_process, :past) }
  let!(:current_process) do
    create(:legislation_process,
           start_date: Date.current - 5.days,
           end_date: Date.current + 5.days,
           debate_start_date: Date.current - 1.day,
           debate_end_date: Date.current + 1.day,
           allegations_start_date: Date.current - 1.day,
           allegations_end_date: Date.current + 1.day)
  end

  {
    "debate" => -> { debate },
    "proposal" => -> { proposal },
    "legislation_process_preview_phase" => -> { current_process },
    "legislation_process_public_phase" => -> { current_process },
    "legislation_process_past" => -> { past_process },
    "legislation_process_results" => -> { past_process }
  }.each do |template, record|
    it "previews and delivers the #{template} template" do
      bulletin = create(:bulletin, template: template)
      title = instance_exec(&record).title

      get admin_bulletin_path(bulletin)

      expect(response.body).to include(title)

      post deliver_admin_bulletin_path(bulletin)

      expect(Newsletter.last.body).to include(title)
    end
  end

  it "links to absolute URLs in the delivered body" do
    create(:geozone)

    %w[debate proposal legislation_process_past].each do |template|
      post deliver_admin_bulletin_path(create(:bulletin, template: template))

      links = Nokogiri::HTML(Newsletter.last.body).css("a").map { |link| link["href"] }

      expect(links).not_to be_empty
      expect(links).to all start_with("http://")
    end
  end

  it "shows the draft publication date once per process" do
    post deliver_admin_bulletin_path(create(:bulletin, template: "legislation_process_past"))

    label = I18n.t("legislation.processes.shared.draft_publication_date")

    expect(Newsletter.last.body.scan(label).size).to eq 1
  end

  it "delivers from the configured sender address" do
    Setting["mailer_from_address"] = "participacion@example.com"

    post deliver_admin_bulletin_path(create(:bulletin))

    expect(Newsletter.last.from).to eq "participacion@example.com"
  end
end
