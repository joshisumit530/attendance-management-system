class ReportsController < ApplicationController
  before_action :require_admin

  def index
    @start_date = parse_date(params[:start_date]) || Date.current.beginning_of_month
    @end_date = parse_date(params[:end_date]) || Date.current
    @start_date, @end_date = @end_date, @start_date if @start_date > @end_date

    @report = AttendanceReport.new(@start_date, @end_date)

    respond_to do |format|
      format.html
      format.csv do
        send_data @report.to_csv, type: "text/csv", filename: export_name("csv")
      end
      format.pdf do
        send_data @report.to_pdf, type: "application/pdf", disposition: "attachment", filename: export_name("pdf")
      end
    end
  end

  private

  def export_name(extension)
    "attendance_report_#{@start_date}_to_#{@end_date}.#{extension}"
  end
end
