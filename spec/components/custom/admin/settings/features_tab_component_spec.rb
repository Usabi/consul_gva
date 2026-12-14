require "rails_helper"

describe Admin::Settings::FeaturesTabComponent do
  it "includes the 2.4.1 feature flags and the custom citizen newsletter flag" do
    component = Admin::Settings::FeaturesTabComponent.new

    expect(component.settings).to include "feature.oidc_login",
                                          "feature.saml_login",
                                          "feature.gdpr.require_consent_for_notifications",
                                          "feature.citizen_newsletter"
  end
end
