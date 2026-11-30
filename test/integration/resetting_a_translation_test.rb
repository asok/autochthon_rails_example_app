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
end
