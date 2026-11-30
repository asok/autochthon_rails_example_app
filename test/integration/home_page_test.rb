require "test_helper"

class HomePageTest < ActionDispatch::IntegrationTest
  test "renders a translation and links to the admin UI" do
    get root_path

    assert_response :success
    assert_select "#greeting", text: "Hello world"
    assert_select "a[href=?]", "/autochthon"
  end
end
