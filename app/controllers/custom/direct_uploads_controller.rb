load Rails.root.join("app", "controllers", "direct_uploads_controller.rb")

class DirectUploadsController
  private

    alias_method :consul_allowed_params, :allowed_params

    def allowed_params
      consul_allowed_params + [:consult_document]
    end
end
