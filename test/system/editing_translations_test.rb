require "application_system_test_case"

class EditingTranslationsTest < ApplicationSystemTestCase
  setup do
    Autochthon.backend.store_translations(:en, { home: { greeting: "Hello world" } }, escape: false)
  end

  test "editing a translation through the admin UI changes the home page text" do
    visit root_path
    assert_selector "#greeting", text: "Hello world"

    click_on "Autochthon admin UI"
    edit_translation "home.greeting", from: "Hello world", to: "Hello from the database"

    visit root_path
    assert_selector "#greeting", text: "Hello from the database"
  end

  private

  # The admin UI is a prebuilt React bundle. Its table shows 10 rows per page
  # and has a filter field per column (Locale, Key, Value); clicking a value
  # cell opens a dialog with a textarea, and "OK" saves it.
  def edit_translation(key, from:, to:)
    key_filter = all("th input", count: 3)[1]
    key_filter.set(key)
    assert_selector :xpath, "//td[text()='#{key}']"
    find(:xpath, "//td[text()='#{from}']").click
    find(:xpath, "//textarea[text()='#{from}']").set(to)
    find(:xpath, "//span[text()='OK']").click
    assert_no_selector "textarea"
    assert_selector :xpath, "//td[text()='#{to}']"
  end
end
