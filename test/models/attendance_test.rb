require "test_helper"

class AttendanceTest < ActiveSupport::TestCase
  test "a valid attendance record saves" do
    attendance = Attendance.new(user: users(:one), date: Date.new(2026, 1, 6), status: "Present")
    assert attendance.save
  end

  test "duplicate entry for the same user and date is rejected (Bug 2 in the report)" do
    duplicate = Attendance.new(user: users(:one), date: attendances(:one).date, status: "Absent")
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:user_id].join, "already has attendance"
  end

  test "the database also blocks duplicates" do
    duplicate = Attendance.new(user: users(:one), date: attendances(:one).date, status: "Absent")
    assert_raises(ActiveRecord::RecordNotUnique) { duplicate.save(validate: false) }
  end

  test "status must be Present or Absent" do
    attendance = Attendance.new(user: users(:one), date: Date.new(2026, 1, 6), status: "Maybe")
    assert_not attendance.valid?
  end

  test "future dates are rejected" do
    attendance = Attendance.new(user: users(:one), date: Date.current + 1, status: "Present")
    assert_not attendance.valid?
  end

  test "attendance percentage counts present days" do
    user = users(:one)
    Attendance.create!(user: user, date: Date.new(2026, 1, 6), status: "Absent")
    assert_equal 50.0, user.attendance_percentage
  end
end
