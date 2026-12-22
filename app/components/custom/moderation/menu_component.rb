load Rails.root.join("app", "components", "moderation", "menu_component.rb")

class Moderation::MenuComponent
  alias_method :consul_links, :links

  def links
    consul_links.insert(-2, hidden_documents_link)
  end

  private

    def hidden_documents_link
      [
        t("moderation.menu.hidden_documents"),
        moderation_documents_path,
        controller_name == "documents",
        class: "documents-link"
      ]
    end
end
