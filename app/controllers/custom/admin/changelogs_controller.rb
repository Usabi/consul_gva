class Admin::ChangelogsController < Admin::BaseController
  def show
    @releases = YAML.load_file(Rails.root.join("config", "changelog.yml"))
  end
end
