class CommentsFilter
  PROCESS_PARAM_FORMAT = /\A(Legislation::Process|Budget):(\d+)\z/
  NO_PROCESS_TYPES = %w[Debate Proposal].freeze

  attr_reader :type, :process, :from, :to, :commentable_type, :commentable_id

  def initialize(params = {})
    params = (params || {}).to_h.with_indifferent_access

    @type = params[:type].presence_in(Comment::COMMENTABLE_TYPES)
    @process = params[:process].presence if valid_process?(params[:process])
    @commentable_type = params[:commentable_type].presence_in(Comment::COMMENTABLE_TYPES)
    @commentable_id = Integer(params[:commentable_id].to_s, exception: false)
    @from = parse_date(params[:from])
    @to = parse_date(params[:to])
  end

  def self.type_options
    Comment::COMMENTABLE_TYPES.map { |type| [type_name(type), type] }
  end

  def self.type_name(type)
    I18n.t("admin.comments.types.#{type.underscore.tr("/", "_")}")
  end

  def self.process_options
    [
      [I18n.t("admin.comments.filter.legislation_processes"),
       Legislation::Process.includes(:translations).order(created_at: :desc).map do |process|
         [process.title, "Legislation::Process:#{process.id}"]
       end],
      [I18n.t("admin.comments.filter.budgets"),
       Budget.includes(:translations).order(created_at: :desc).map do |budget|
         [budget.name, "Budget:#{budget.id}"]
       end],
      [I18n.t("admin.comments.filter.without_process"),
       [[I18n.t("admin.comments.filter.debates"), "Debate"],
        [I18n.t("admin.comments.filter.proposals"), "Proposal"]]]
    ]
  end

  def comments
    scope = Comment.sort_by_newest
    scope = scope.where(commentable_type: type) if type
    scope = scope.where(id: comments_of_process) if process
    scope = scope.where(commentable_type: commentable_type, commentable_id: commentable_id) if commentable?
    scope = scope.where(created_at: from.beginning_of_day..) if from
    scope = scope.where(created_at: ..to.end_of_day) if to
    scope
  end

  private

    def commentable?
      commentable_type.present? && commentable_id.present?
    end

    def valid_process?(value)
      value.to_s.match?(PROCESS_PARAM_FORMAT) || value.to_s.in?(NO_PROCESS_TYPES)
    end

    def parse_date(value)
      Date.iso8601(value.to_s).in_time_zone
    rescue Date::Error
      nil
    end

    def comments_of_process
      case process
      when *NO_PROCESS_TYPES
        Comment.unscoped.where(commentable_type: process).select(:id)
      else
        kind, id = process.match(PROCESS_PARAM_FORMAT).captures
        kind == "Budget" ? comments_of_budget(id) : comments_of_legislation_process(id)
      end
    end

    def comments_of_budget(budget_id)
      investments = Budget::Investment.unscoped.where(budget_id: budget_id).select(:id)

      Comment.unscoped.where(commentable_type: "Budget::Investment", commentable_id: investments).select(:id)
    end

    def comments_of_legislation_process(process_id)
      draft_versions = Legislation::DraftVersion.unscoped.where(legislation_process_id: process_id)
      annotations = Legislation::Annotation.unscoped
                                           .where(legislation_draft_version_id: draft_versions.select(:id))

      commentables = {
        "Legislation::Question" => Legislation::Question.unscoped.where(legislation_process_id: process_id),
        "Legislation::Proposal" => Legislation::Proposal.unscoped.where(legislation_process_id: process_id),
        "Legislation::Annotation" => annotations
      }

      commentables.map do |type, relation|
        Comment.unscoped.where(commentable_type: type, commentable_id: relation.select(:id)).select(:id)
      end.reduce { |memo, relation| memo.or(relation) }
    end
end
