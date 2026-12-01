require "test_helper"

# Edit mode is on by default only in development. In test (as in production)
# an editor turns it on for their browser with the toggle on the admin page,
# which POSTs to /autochthon/edit_mode and sets a signed cookie.
class EditModeTest < ActionDispatch::IntegrationTest
  # Sinatra (under Autochthon) only answers localhost hosts unless RACK_ENV is
  # production, and integration tests default to www.example.com.
  setup { host! "localhost" }

  test "pages render as normal until edit mode is turned on" do
    get root_path

    assert_select "#greeting", text: "Hello world"
    assert_select "script#autochthon-keys", count: 0
    assert_select "script[src=?]", "/autochthon/editor.js", count: 0
  end

  test "turning edit mode on loads the in-context editor on the app's pages" do
    toggle_edit_mode(true)
    get root_path

    assert_select "script#autochthon-keys"
    assert_select "script[src=?]", "/autochthon/editor.js"
    assert_select "script[src=?]", "/autochthon/dialog.js"
    keys = JSON.parse(css_select("script#autochthon-keys").first.text).values.map { |entry| entry["key"] }
    assert_includes keys, "home.greeting"
    assert_includes keys, "home.page_title"
    assert_includes keys, "home.newsletter.email_placeholder"
    assert_includes keys, "home.newsletter.frequencies.weekly"
  end

  test "turning edit mode off again renders the pages as normal" do
    toggle_edit_mode(true)
    toggle_edit_mode(false)
    get root_path

    assert_select "script#autochthon-keys", count: 0
  end

  test "requests from other machines get neither the admin page nor edit mode" do
    toggle_edit_mode(true)

    get autochthon_path, env: { "REMOTE_ADDR" => "203.0.113.7" }
    assert_response :forbidden

    get root_path, env: { "REMOTE_ADDR" => "203.0.113.7" }
    assert_select "script#autochthon-keys", count: 0
  end

  private

  def toggle_edit_mode(enabled)
    post "/autochthon/edit_mode",
      params: { enabled: enabled }.to_json,
      headers: { "Content-Type" => "application/json", "Sec-Fetch-Site" => "same-origin" }
    assert_response :success
  end
end
