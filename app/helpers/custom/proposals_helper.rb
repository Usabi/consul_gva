module Custom::ProposalsHelper
  # Upstream moved these to Proposals::SupportsComponent, but the bulletin emails still need them
  def progress_bar_percentage(proposal)
    supports_ratio(proposal).floor
  end

  def supports_percentage(proposal)
    ratio = supports_ratio(proposal)
    ratio = 0.1 if ratio > 0 && ratio < 0.1

    number_to_percentage(ratio, strip_insignificant_zeros: true, precision: 1)
  end

  def supports_ratio(proposal)
    [proposal.total_votes.to_f * 100 / Proposal.votes_needed_for_success, 100].min
  end

  def budget_phase_selecting?
    Budget.find_by(phase: "selecting").present?
  end

  def proposals_tabs
    tabs = {
      "proposals" => admin_proposals_path
    }
    if current_user&.administrator? || (current_user&.legislator? && current_user == process.user)
      tabs = tabs.merge({ "help_text" => help_page_admin_proposals_path })
    end
    tabs
  end
end
