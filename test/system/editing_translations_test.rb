require "application_system_test_case"

class EditingTranslationsTest < ApplicationSystemTestCase
  # Autochthon edits what the database holds; bin/setup imports the YAML into
  # it, these tests store just what they edit.
  setup do
    Autochthon.backend.store_translations(:en, {
      home: { greeting: "Hello world", newsletter: { email_placeholder: "you@example.com" } }
    }, escape: false)
  end

  test "editing a translation on the admin page changes the home page text" do
    visit root_path
    assert_selector "#greeting", text: "Hello world"

    click_on "Autochthon admin UI"
    fill_in "q", with: "home.greeting"
    click_button "Filter"
    find(:xpath, "//tbody/tr[td[@class='key']='home.greeting']").click_button("Edit")
    save_in_dialog(from: "Hello world", to: "Hello from the database")
    assert_selector "td.value", text: "Hello from the database"

    visit root_path
    assert_selector "#greeting", text: "Hello from the database"
  end

  test "editing a translation in context, right on the home page" do
    turn_edit_mode_on

    visit root_path
    find("#greeting").click
    save_in_dialog(from: "Hello world", to: "Hello in context")

    # Shown in place, without a reload, and stored.
    assert_selector "#greeting", text: "Hello in context"
    visit root_path
    assert_selector "#greeting", text: "Hello in context"
  end

  test "editing a placeholder from the right-click menu" do
    turn_edit_mode_on

    visit root_path
    find("#email").right_click
    within("[data-autochthon='menu']") { find("button", text: "home.newsletter.email_placeholder").click }
    save_in_dialog(from: "you@example.com", to: "name@example.com")

    assert_equal "name@example.com", find("#email")["placeholder"]
  end

  private

  def turn_edit_mode_on
    visit autochthon_path
    click_button "Turn on"
    assert_selector "[data-autochthon='edit-mode']", text: "Edit mode is on"
  end

  def save_in_dialog(from:, to:)
    within("dialog[open]") do
      assert_equal from, find("textarea:enabled").value
      find("textarea").set(to)
      click_button "Save", exact: true
    end
    assert_no_selector "dialog[open]"
  end
end
