# frozen_string_literal: true

require "capybara"

# Chrome 158+ rejects origin "*" in Storage.clearDataForOrigin, which Capybara
# 3.40.0 still sends on ChromeDriver#reset!, raising:
#   Selenium::WebDriver::Error::InvalidArgumentError: invalid argument: * is not a valid URL
# See https://github.com/teamcapybara/capybara/issues/2865.
#
# Intercept that call and clear cookies via Network.clearBrowserCookies (the CDP
# command Capybara already uses), limiting the remaining storage types to the
# app server origin.
#
# Remove this file once a Capybara release that fixes #2865 is available.
if Gem.loaded_specs["capybara"].version <= Gem::Version.new("3.40.0") &&
   defined?(Capybara::Selenium::Driver::ChromeDriver)
  module Capybara::Selenium::Driver::ChromeDriver
    alias_method :clear_data_for_origin_original, :execute_cdp

    def execute_cdp(cmd, params = {})
      wildcard_origin = cmd == "Storage.clearDataForOrigin" && params[:origin] == "*"
      return clear_data_for_origin_original(cmd, params) unless wildcard_origin

      types = params[:storageTypes].to_s.split(",")

      clear_data_for_origin_original("Network.clearBrowserCookies") if types.delete("cookies")

      origin = Capybara.current_session.server&.base_url
      return unless origin && types.any?

      clear_data_for_origin_original(cmd, params.merge(origin: origin, storageTypes: types.join(",")))
    end
  end
end
