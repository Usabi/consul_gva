# frozen_string_literal: true

require "capybara"

# Chrome 134+ occasionally raises, instead of StaleElementReferenceError:
#   Selenium::WebDriver::Error::UnknownError: unknown error: unhandled inspector
#   error: {"code":-32000,"message":"Node with given id does not belong to the document"}
# when a node is read right after a navigation has replaced the document
# (see https://github.com/teamcapybara/capybara/issues/2800).
#
# Capybara only retries errors listed in the driver's invalid_element_errors,
# which matches on error class alone, so UnknownError is treated as fatal.
# Treat this single message as retryable so Capybara's synchronize retries the
# transient stale-node race instead of failing.
#
# Remove this once a Capybara release handles it.
if Gem.loaded_specs["capybara"].version <= Gem::Version.new("3.40.0")
  module CapybaraChromeStaleNodeRetry
    STALE_NODE_MESSAGE = "Node with given id does not belong to the document"

    def catch_error?(error, errors = nil)
      super ||
        (error.is_a?(Selenium::WebDriver::Error::UnknownError) &&
         error.message.include?(STALE_NODE_MESSAGE))
    end
  end

  Capybara::Node::Base.prepend(CapybaraChromeStaleNodeRetry)
end
