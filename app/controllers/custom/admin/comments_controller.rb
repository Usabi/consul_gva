load Rails.root.join("app", "controllers", "admin", "comments_controller.rb")

class Admin::CommentsController
  helper_method :filter_params

  def index
    @filter = CommentsFilter.new(filter_params)
    comments = @filter.comments

    respond_to do |format|
      format.html do
        @comments = comments.page(params[:page])
        @summaries = CommentSummary.for(@comments)
      end

      format.xlsx do
        @summaries = CommentSummary.each_in_batches(comments)
        render xlsx: "index",
               filename: "#{t("admin.comments.export.filename")}-#{Date.current}.xlsx"
      end
    end
  end

  private

    def filter_params
      params.permit(:type, :process, :from, :to, :commentable_type, :commentable_id).to_h.symbolize_keys
    end
end
