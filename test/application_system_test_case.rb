require "test_helper"

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  # Chrome 159 rejects Capybara 3.40's wildcard Storage.clearDataForOrigin.
  # Close the browser before Rails resets the session so each test starts clean.
  def after_teardown
    page.driver.quit
  ensure
    super
  end
end
