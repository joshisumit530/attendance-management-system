require "test_helper"
require_relative "../support/auth_helper"

class ReportsTest < ActionDispatch::IntegrationTest
  include AuthHelper

  setup { log_in_as_admin }

  test "TC004 report displays summary for a date range" do
    get reports_path(start_date: "2026-01-01", end_date: "2026-01-31")
    assert_response :success
    assert_select "td", "Ravi Sharma"
    assert_select "td", "Priya Mehta"
  end

  test "report counts present and absent days inside the range only" do
    Attendance.create!(user: users(:one), date: Date.new(2026, 2, 2), status: "Absent")

    report = AttendanceReport.new(Date.new(2026, 1, 1), Date.new(2026, 1, 31))
    row = report.rows.find { |r| r.user == users(:one) }
    assert_equal 1, row.present
    assert_equal 0, row.absent
    assert_equal 100.0, row.percentage
    assert_equal Date.new(2026, 1, 5), row.last_date
  end

  test "csv export" do
    get reports_path(format: :csv, start_date: "2026-01-01", end_date: "2026-01-31")
    assert_response :success
    assert_equal "text/csv", response.media_type
    assert_includes response.body, "Days Present"
    assert_includes response.body, "Ravi Sharma"
  end

  test "pdf export" do
    get reports_path(format: :pdf, start_date: "2026-01-01", end_date: "2026-01-31")
    assert_response :success
    assert_equal "application/pdf", response.media_type
    assert response.body.start_with?("%PDF")
  end

  test "start date after end date is swapped instead of failing" do
    get reports_path(start_date: "2026-01-31", end_date: "2026-01-01")
    assert_response :success
  end
end
