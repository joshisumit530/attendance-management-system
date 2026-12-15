require "csv"

# Builds the date-range summary shown on the Reports screen and exported as CSV / PDF.
class AttendanceReport
  Row = Struct.new(:user, :present, :absent, :last_date, keyword_init: true) do
    def total
      present + absent
    end

    def percentage
      total.zero? ? 0.0 : (present * 100.0 / total).round(1)
    end
  end

  HEADERS = ["User ID", "Name", "Role", "Days Present", "Days Absent", "Attendance %", "Last Attendance"].freeze

  attr_reader :start_date, :end_date

  def initialize(start_date, end_date)
    @start_date = start_date
    @end_date = end_date
  end

  def rows
    @rows ||= begin
      scope = Attendance.where(date: start_date..end_date)
      counts = scope.group(:user_id, :status).count
      last_dates = scope.group(:user_id).maximum(:date)

      User.order(:name).map do |user|
        Row.new(
          user: user,
          present: counts[[user.id, "Present"]] || 0,
          absent: counts[[user.id, "Absent"]] || 0,
          last_date: last_dates[user.id]
        )
      end
    end
  end

  def to_csv
    CSV.generate do |csv|
      csv << HEADERS
      rows.each { |row| csv << table_values(row) }
    end
  end

  def to_pdf
    require "prawn"
    require "prawn/table"

    data = [HEADERS] + rows.map { |row| table_values(row).map { |value| pdf_safe(value) } }

    pdf = Prawn::Document.new(page_size: "A4", page_layout: :landscape, margin: 36)
    pdf.text "Attendance Report", size: 20, style: :bold
    pdf.text "Period: #{start_date.strftime('%d %b %Y')} to #{end_date.strftime('%d %b %Y')}", size: 10
    pdf.move_down 12
    pdf.table(data, header: true, width: pdf.bounds.width,
                    row_colors: %w[EEF6FC FFFFFF], cell_style: { size: 9, padding: 5 }) do
      row(0).font_style = :bold
      row(0).background_color = "3498DB"
      row(0).text_color = "FFFFFF"
    end
    pdf.render
  end

  private

  def table_values(row)
    [
      row.user.user_code,
      row.user.name,
      row.user.role,
      row.present,
      row.absent,
      "#{row.percentage}%",
      row.last_date ? row.last_date.strftime("%d-%b-%Y") : "-"
    ]
  end

  # Prawn's built-in fonts only cover Windows-1252; replace anything else instead of crashing.
  def pdf_safe(value)
    value.to_s.encode("Windows-1252", invalid: :replace, undef: :replace, replace: "?").encode("UTF-8")
  end
end
