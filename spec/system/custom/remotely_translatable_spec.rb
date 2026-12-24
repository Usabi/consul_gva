require "rails_helper"

describe "Remotely translatable" do
  factories = [
    :budget_investment,
    :debate,
    :legislation_process,
    :proposal
  ]

  let(:factory) { factories.sample }
  let!(:resource) { create(factory) }
  let(:provider) { [RemoteTranslations::Llm, RemoteTranslations::Microsoft].sample }
  let(:client) { provider::Client }
  let(:available_locales) { provider::AvailableLocales }
  let(:path) do
    paths = []
    paths = [show_path, index_path] if factory != :legislation_process
    paths << root_path if factory != :budget_investment
    paths.sample
  end
  let(:path_in_spanish) { "#{path}?locale=es" }
  let(:show_path) { polymorphic_path(resource) }
  let(:index_path) do
    if factory == :budget_investment
      budget_investments_path(resource.budget)
    else
      polymorphic_path(factory.to_s.pluralize.to_sym)
    end
  end

  before do
    allow(available_locales).to receive(:locales).and_return(%w[de en es fr pt zh-Hans])
    allow(RemoteTranslations::Caller).to receive_messages(
      translation_provider: provider,
      llm?: provider == RemoteTranslations::Llm
    )
    provider == RemoteTranslations::Llm ? enable_llm_provider : enable_microsoft_provider
  end

  context "Button to request remote translation" do
    scenario "should not be present when new current locale translation exists" do
      add_translations(resource, :es)
      visit path

      expect(page).not_to have_button "Translate page"

      select_language("Cast")

      expect(page).not_to have_button "Traducir página"
    end

    context "on show path" do
      let(:path) { show_path }
      let(:factory) { (factories - [:legislation_process]).sample }

      describe "should evaluate missing translations on resource comments" do
        scenario "display when exists resource translations but the comment does not have a translation" do
          add_translations(resource, :es)
          create(:comment, commentable: resource)
          visit path

          expect(page).not_to have_button "Translate page"

          select_language("Cast")

          expect(page).to have_button "Traducir página"
        end

        scenario "not display when exists resource translations but his comment has translations" do
          add_translations(resource, :es)
          create_comment_with_translations(resource, :es)
          visit path

          expect(page).not_to have_button "Translate page"

          select_language("Cast")

          expect(page).not_to have_button "Traducir página"
        end
      end
    end

    context "on index path" do
      let(:path) { index_path }
      let(:factory) { (factories - [:legislation_process]).sample }

      describe "should ignore missing translations on resource comments" do
        scenario "is not present when a resource translation exists but its comment has not translations" do
          add_translations(resource, :es)
          create(:comment, commentable: resource)

          visit path

          expect(page).not_to have_button "Translate page"

          select_language("Cast")

          expect(page).not_to have_button "Traducir página"
        end
      end

      describe "should evaluate missing translations on featured resources" do
        let(:factory) { [:debate, :proposal].sample }

        scenario "display when exists featured resources without translations" do
          add_translations(resource, :es)
          send("create_featured_#{factory.to_s.pluralize}")

          visit path

          expect(page).not_to have_button "Translate page"

          select_language("Cast")

          expect(page).to have_button "Traducir página"
        end
      end
    end

    context "with delayed job active", :delay_jobs do
      scenario "should not be present when an equal RemoteTranslation is enqueued" do
        create(:remote_translation, remote_translatable: resource, locale: :es)
        visit path_in_spanish

        expect(page).to have_content "En un breve periodo de tiempo refrescando la página " \
                                     "podrá ver todo el contenido en su idioma"
        expect(page).not_to have_button "Traducir página"
      end
    end
  end

  context "After click remote translations button" do
    context "with delayed jobs", :delay_jobs do
      scenario "shows informative text when content is enqueued" do
        visit path_in_spanish

        click_button "Traducir página"

        expect(page).not_to have_button "Traducir página"
        expect(page).to have_content "Se han solicitado correctamente las traducciones."
        expect(page).to have_content "En un breve periodo de tiempo refrescando la página " \
                                     "podrá ver todo el contenido en su idioma"

        refresh

        expect(page).not_to have_content "Se han solicitado correctamente las traducciones."
        expect(page).not_to have_button "Traducir página"
        expect(page).to have_content "En un breve periodo de tiempo refrescando la página " \
                                     "podrá ver todo el contenido en su idioma"
      end
    end
  end

  def add_translations(resource, locale)
    new_translation = resource.translations.first.dup
    new_translation.update!(locale: locale)
    resource
  end

  def create_comment_with_translations(resource, locale)
    comment = create(:comment, commentable: resource)
    add_translations(comment, locale)
  end

  def generate_response(resource)
    field_text = Faker::Lorem.characters(number: 10)
    resource.translated_attribute_names.map { field_text }
  end

  def enable_llm_provider
    Setting["llm.provider"] = "OpenAI"
    Setting["llm.model"] = "gpt-4o"
    Setting["llm.use_llm_for_translations"] = true
    stub_secrets(llm: { openai_api_key: "1234" })
  end

  def enable_microsoft_provider
    Setting["feature.remote_translations"] = true
    stub_secrets(microsoft_api_key: "123")
  end
end
