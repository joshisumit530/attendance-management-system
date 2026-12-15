class DashboardController < ApplicationController
  def show
    if admin?
      load_admin_metrics
      render :admin
    else
      load_user_summary
      render :user
    end
  end

  private

  def load_admin_metrics
    today = Date.current
    @total_users = User.count
    @total_entries = Attendance.count
    @present_today = Attendance.on(today).present_status.count
    @absent_today = Attendance.on(today).absent_status.count
    @unmarked_today = @total_users - @present_today - @absent_today
  end

  def load_user_summary
    @attendances = current_account.attendances.order(date: :desc).limit(60)
    @present_days = current_account.present_days
    @absent_days = current_account.absent_days
    @percentage = current_account.attendance_percentage
  end
end
