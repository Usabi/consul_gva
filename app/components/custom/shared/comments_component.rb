class Shared::CommentsComponent < ApplicationComponent; end

load Rails.root.join("app", "components", "shared", "comments_component.rb")

class Shared::CommentsComponent
  delegate :current_user, to: :helpers

  def export_comments?
    current_user.present? &&
      (current_user.administrator? || current_user.legislator? ||
       current_user.budget_manager? || current_user.supporter?)
  end

  def export_comments_path
    admin_comments_path(format: :xlsx,
                        commentable_type: record.class.base_class.name,
                        commentable_id: record.id)
  end
end
