require "rails_helper"

describe "Legislation proposals edit denied" do
  let(:process) { create(:legislation_process, :in_proposals_phase) }
  let(:author) { create(:user, :level_two) }
  let(:proposal) { create(:legislation_proposal, process: process, author: author) }

  scenario "shows the alert in the locale of the request" do
    create(:vote, votable: proposal)
    login_as(author)

    get edit_legislation_process_proposal_path(process, proposal, locale: :es)

    expect(response).to redirect_to legislation_process_proposal_path(process, proposal)
    expect(flash[:alert]).to eq "No se puede editar: la propuesta ya ha recibido apoyos."
  end
end
