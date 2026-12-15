require "test_helper"
require_relative "../support/auth_helper"

class UsersManagementTest < ActionDispatch::IntegrationTest
  include AuthHelper

  def valid_params(overrides = {})
    { user: { user_code: "U200", name: "New Person", email: "new@example.com", phone: "9999999999",
              role: "Employee", password: "secret12", password_confirmation: "secret12" }.merge(overrides) }
  end

  test "TC005 admin can add a new user" do
    log_in_as_admin
    assert_difference "User.count", 1 do
      post users_path, params: valid_params
    end
    assert_redirected_to users_path
    assert User.find_by!(user_code: "U200").authenticate("secret12")
  end

  test "duplicate User ID or email is rejected" do
    log_in_as_admin
    assert_no_difference "User.count" do
      post users_path, params: valid_params(user_code: "u101")
    end
    assert_response :unprocessable_entity

    assert_no_difference "User.count" do
      post users_path, params: valid_params(email: "RAVI@example.com")
    end
  end

  test "admin can update a user without changing the password" do
    log_in_as_admin
    patch user_path(users(:one)), params: { user: { name: "Ravi S.", password: "", password_confirmation: "" } }
    assert_redirected_to users_path
    assert_equal "Ravi S.", users(:one).reload.name
    assert users(:one).authenticate("password123")
  end

  test "deleting a user also deletes their attendance" do
    log_in_as_admin
    assert_difference [ "User.count", "Attendance.count" ], -1 do
      delete user_path(users(:one))
    end
  end

  test "regular users cannot add users" do
    log_in_as_user
    assert_no_difference "User.count" do
      post users_path, params: valid_params
    end
    assert_redirected_to root_path
  end
end
