require "test_helper"
require_relative "../support/auth_helper"

class AuthenticationTest < ActionDispatch::IntegrationTest
  include AuthHelper

  test "TC001 login with valid credentials redirects to dashboard" do
    log_in_as_admin
    assert_redirected_to root_path
    follow_redirect!
    assert_response :success
    assert_select "h1", "Admin Dashboard"
  end

  test "TC001 a user logs in with their User ID and sees the user dashboard" do
    log_in_as_user
    follow_redirect!
    assert_select "h1", "User Dashboard"
  end

  test "TC002 login with invalid credentials shows an error" do
    post login_path, params: { login_id: "admin@example.com", password: "wrong", role: "Admin" }
    assert_response :unprocessable_entity
    assert_select ".flash-alert", /Invalid login ID/
  end

  test "an admin cannot log in through the User role and vice versa" do
    post login_path, params: { login_id: "admin@example.com", password: "admin123", role: "User" }
    assert_response :unprocessable_entity
  end

  test "pages require login" do
    get users_path
    assert_redirected_to login_path
  end

  test "a regular user cannot reach admin pages" do
    log_in_as_user
    get users_path
    assert_redirected_to root_path
    get reports_path
    assert_redirected_to root_path
    get new_attendance_path
    assert_redirected_to root_path
  end

  test "logout ends the session" do
    log_in_as_admin
    delete logout_path
    get root_path
    assert_redirected_to login_path
  end

  test "password can be changed from Settings" do
    log_in_as_admin
    patch password_path, params: { current_password: "admin123", password: "newpass1", password_confirmation: "newpass1" }
    assert_redirected_to root_path
    assert admins(:one).reload.authenticate("newpass1")
  end
end
