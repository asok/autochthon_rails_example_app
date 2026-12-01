require "test_helper"

class ResettingATranslationTest < ActionDispatch::IntegrationTest
  test "deleting the database copy brings back the YAML text" do
    Autochthon.backend.store_translations(:en, { home: { greeting: "Hello from the database" } }, escape: false)
    get root_path
    assert_select "#greeting", text: "Hello from the database"

    delete translations_path, params: { key: "home.greeting" }
    follow_redirect!

    assert_select "#greeting", text: "Hello world"
  end

  test "is refused when the Autochthon authorize hook denies the request" do
    Autochthon.backend.store_translations(:en, { home: { greeting: "Hello from the database" } }, escape: false)
    authorize = Autochthon.authorize
    Autochthon.authorize = ->(_request) { false }

    delete translations_path, params: { key: "home.greeting" }

    assert_response :forbidden
    assert Autochthon.backend.exists?(:en, "home.greeting")
  ensure
    Autochthon.authorize = authorize
  end
end
