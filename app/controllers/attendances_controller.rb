class AttendancesController < ApplicationController
  before_action :require_admin
  before_action :set_attendance, only: %i[edit update destroy]

  # View Attendance: filter by date, user and status. Newest first, capped at 200 rows.
  def index
    @date = parse_date(params[:date])
    @user_id = params[:user_id].presence
    @status = params[:status].presence_in(Attendance::STATUSES)

    scope = Attendance.includes(:user).order(date: :desc, id: :desc)
    scope = scope.where(date: @date) if @date
    scope = scope.where(user_id: @user_id) if @user_id
    scope = scope.where(status: @status) if @status
    @attendances = scope.limit(200)
  end

  # Mark Attendance (one user, one date)
  def new
    @attendance = Attendance.new(date: parse_date(params[:date]) || Date.current, status: "Present")
  end

  def create
    @attendance = Attendance.new(attendance_params)

    if @attendance.save
      redirect_to attendances_path(date: @attendance.date), notice: "Attendance saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @attendance.update(attendance_params)
      redirect_to attendances_path(date: @attendance.date), notice: "Attendance updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @attendance.destroy
    redirect_to attendances_path(date: @attendance.date), notice: "Attendance record deleted."
  end

  # Mark Attendance for everybody on one date.
  def bulk
    @date = parse_date(params[:date]) || Date.current
    @users = User.order(:name)
    @existing = Attendance.on(@date).index_by(&:user_id)
  end

  def bulk_save
    date = parse_date(params[:date])
    return redirect_to(bulk_attendances_path, alert: "Please choose a valid date.") if date.nil?

    statuses = params.fetch(:statuses, {}).permit!.to_h
    valid_ids = User.where(id: statuses.keys).pluck(:id)

    saved = 0
    failed = []
    Attendance.transaction do
      valid_ids.each do |user_id|
        status = statuses[user_id.to_s]
        next unless Attendance::STATUSES.include?(status)

        record = Attendance.find_or_initialize_by(user_id: user_id, date: date)
        record.status = status
        if record.save
          saved += 1
        else
          failed << record.errors.full_messages.to_sentence
        end
      end
    end

    if failed.any?
      redirect_to bulk_attendances_path(date: date), alert: "Saved #{saved}; #{failed.first}"
    else
      redirect_to attendances_path(date: date), notice: "Attendance saved for #{saved} users."
    end
  end

  private

  def set_attendance
    @attendance = Attendance.find(params[:id])
  end

  def attendance_params
    params.require(:attendance).permit(:user_id, :date, :status)
  end
end
