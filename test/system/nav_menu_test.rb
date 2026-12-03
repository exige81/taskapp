require "application_system_test_case"

class NavMenuTest < ApplicationSystemTestCase
  setup do
    sign_in_as users(:normal_user)
  end

  test "menu opens from the button and logs out" do
    assert_no_link "logout_link"

    click_button "nav-menu-button"
    assert_selector "#nav-menu-button[aria-expanded=true]"
    click_link "logout_link"

    assert_link "login_link"
    assert_no_selector "#nav-menu-button"
  end

  test "menu closes on a second click, an outside click and Escape" do
    click_button "nav-menu-button"
    assert_link "logout_link"
    click_button "nav-menu-button"
    assert_no_link "logout_link"

    click_button "nav-menu-button"
    find("main h1").click
    assert_no_link "logout_link"
    assert_selector "#nav-menu-button[aria-expanded=false]"

    click_button "nav-menu-button"
    find("#nav-menu-button").send_keys(:escape)
    assert_no_link "logout_link"
    assert_equal "nav-menu-button", page.evaluate_script("document.activeElement.id")
  end

  test "menu sits at the right of the header" do
    header_right = page.evaluate_script("document.querySelector('.navwrapper').getBoundingClientRect().right")
    button_right = page.evaluate_script("document.querySelector('#nav-menu-button').getBoundingClientRect().right")
    assert_in_delta header_right, button_right, 40
  end
end
