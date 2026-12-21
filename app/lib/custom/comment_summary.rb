class CommentSummary
  attr_reader :comment

  delegate :id, :created_at, to: :comment

  def initialize(comment)
    @comment = comment
  end

  def body
    comment.body
  end

  def author
    comment.author.username
  end

  def type
    CommentsFilter.type_name(comment.commentable_type)
  end

  def commentable
    comment.commentable
  end

  def linkable?
    !commentable.hidden?
  end

  def votes_up
    comment.cached_votes_up
  end

  def votes_down
    comment.cached_votes_down
  end

  def process_name
    case commentable
    when Legislation::Annotation then commentable.draft_version.process.title
    when Legislation::Question, Legislation::Proposal then commentable.process.title
    when Budget::Investment then commentable.budget.name
    when Debate then I18n.t("admin.comments.filter.debates")
    when Proposal then I18n.t("admin.comments.filter.proposals")
    when Poll then commentable.title
    when Topic then topic_process_name
    end
  end

  def title
    if commentable.is_a?(Legislation::Annotation)
      "#{commentable.draft_version.title} - «#{commentable.quote}»"
    else
      commentable.title
    end
  end

  private

    def topic_process_name
      community = commentable.community

      if community.investment
        community.investment.budget.name
      else
        I18n.t("admin.comments.filter.proposals")
      end
    end
end
