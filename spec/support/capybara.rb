require "capybara/rspec"
require "selenium/webdriver"

# webdrivers gem hooks into Selenium but uses a deprecated Google URL that returns 404 for Chrome > 115.
# Clear its hook so Selenium Manager (built into selenium-webdriver 4.6+) handles driver management instead.
Selenium::WebDriver::Chrome::Service.driver_path = nil

Capybara.register_driver :headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new.tap do |opts|
    opts.add_argument "--headless"
    opts.add_argument "--no-sandbox"
    opts.add_argument "--disable-dev-shm-usage"
    opts.add_argument "--window-size=1200,800"
    opts.add_argument "--ignore-certificate-errors"
    opts.add_argument "--proxy-server=#{Billy.proxy.host}:#{Billy.proxy.port}"
    opts.add_argument "--proxy-bypass-list=127.0.0.1;localhost;lvh.me;*.lvh.me"
    opts.add_argument "--disable-features=DeferRendererTasksAfterInput"
    opts.binary = ENV["CHROME_BIN"] if ENV["CHROME_BIN"].present?
  end

  Capybara::Selenium::Driver.new(
    app,
    browser: :chrome,
    options: options
  )
end

Capybara.configure do |config|
  config.default_driver = :headless_chrome
  config.javascript_driver = :headless_chrome
  config.server = :puma, { Silent: true }
  config.default_max_wait_time = 10
  config.exact = true
  config.enable_aria_label = true
  config.disable_animation = true

  if ENV["TEST_ENV_NUMBER"]
    port = 9887 + ENV["TEST_ENV_NUMBER"].to_i
    config.server_port = port
    config.app_host = "http://127.0.0.1:#{port}"
  else
    config.app_host = "http://127.0.0.1"
  end
end
