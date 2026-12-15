require "test_helper"
require_relative "../support/auth_helper"

class AttendanceFlowTest < ActionDispatch::IntegrationTest
  include AuthHelper

  setup { log_in_as_admin }

  test "TC003 mark attendance for a user" do
    assert_difference "Attendance.count", 1 do
      post attendances_path, params: { attendance: { user_id: users(:one).id, date: "2026-01-06", status: "Present" } }
    end
    assert_redirected_to attendances_path(date: Date.new(2026, 1, 6))
  end

  test "marking the same user and date twice does not create a duplicate" do
    assert_no_difference "Attendance.count" do
      post attendances_path, params: { attendance: { user_id: users(:one).id, date: attendances(:one).date, status: "Absent" } }
    end
    assert_response :unprocessable_entity
  end

  test "admin can edit and delete a record" do
    patch attendance_path(attendances(:one)), params: { attendance: { status: "Absent" } }
    assert_equal "Absent", attendances(:one).reload.status

    assert_difference "Attendance.count", -1 do
      delete attendance_path(attendances(:one))
    end
  end

  test "bulk save updates existing records without duplicating them" do
    assert_no_difference "Attendance.count" do
      post bulk_attendances_path, params: {
        date: "2026-01-05",
        statuses: { users(:one).id.to_s => "Absent", users(:two).id.to_s => "Present" }
      }
    end
    assert_equal "Absent", attendances(:one).reload.status
    assert_equal "Present", attendances(:two).reload.status
  end

  test "bulk save creates records for a new date" do
    assert_difference "Attendance.count", 2 do
      post bulk_attendances_path, params: {
        date: "2026-01-06",
        statuses: { users(:one).id.to_s => "Present", users(:two).id.to_s => "Absent" }
      }
    end
    assert_redirected_to attendances_path(date: Date.new(2026, 1, 6))
  end

  test "bulk save ignores invalid statuses" do
    assert_no_difference "Attendance.count" do
      post bulk_attendances_path, params: { date: "2026-02-01", statuses: { users(:one).id.to_s => "Hacked" } }
    end
  end

  test "view attendance can be filtered by date" do
    get attendances_path(date: "2026-01-05")
    assert_response :success
    assert_select "td", "Ravi Sharma"
  end

  test "user dashboard shows only that user's records" do
    delete logout_path
    log_in_as_user(users(:one))
    get root_path
    assert_select "td", text: "2026-01-05"
    assert_select "td", text: "Priya Mehta", count: 0
  end
end
