# Demo data taken from the project report (Fig 5.6 - Database Summary), plus a couple of
# weeks of recent attendance so the dashboard and reports are not empty.
# Safe to run more than once. CHANGE THESE PASSWORDS before using this anywhere real.

ADMIN_PASSWORD = "admin123".freeze
USER_PASSWORD = "password123".freeze

admins = [
  ["Rajendra Singh Mahara", "rajendramahara088@gmail.com"],
  ["Sumit joshi", "sumitjoshi@gmail.com"],
  ["Anita Mehra", "anita.mehra@example.com"],
  ["Suresh Yadav", "suresh.yadav@example.com"],
  ["Rahul Verma", "rahul.verma@example.com"],
  ["Neha Kapoor", "neha.kapoor@example.com"]
]

admins.each do |name, email|
  Admin.find_or_create_by!(email: email) do |admin|
    admin.name = name
    admin.password = ADMIN_PASSWORD
  end
end

students = [
  ["Raju", "raju@example.com"],
  ["Anita Mehra", "anita@example.com"],
  ["Suresh Yadav", "suresh@example.com"],
  ["Deepak Kumar", "deepak@example.com"],
  ["Pooja Singh", "pooja@example.com"],
  ["Rahul Verma", "rahul@example.com"],
  ["Neha Kapoor", "neha@example.com"],
  ["Amit Joshi", "amit@example.com"],
  ["Kajal Rathore", "kajal@example.com"],
  ["Nikhil Sharma", "nikhil@example.com"],
  ["Sneha Pandey", "sneha@example.com"]
]

users = students.each_with_index.map do |(name, email), index|
  User.find_or_create_by!(email: email) do |user|
    user.user_code = format("U%03d", 101 + index)
    user.name = name
    user.role = "Student"
    user.password = USER_PASSWORD
  end
end

# Records exactly as shown in the report (2025-07-24 for users 1-10, then two on 2025-07-25).
report_day = Date.new(2025, 7, 24)
%w[Present Present Absent Present Absent Present Present Present Absent Present].each_with_index do |status, index|
  Attendance.find_or_create_by!(user: users[index], date: report_day) { |a| a.status = status }
end
Attendance.find_or_create_by!(user: users[0], date: report_day + 1) { |a| a.status = "Absent" }
Attendance.find_or_create_by!(user: users[1], date: report_day + 1) { |a| a.status = "Present" }

# Recent weekdays (deterministic pattern, roughly one absence in five).
((Date.current - 14)..Date.current).reject { |day| day.saturday? || day.sunday? }.each do |day|
  users.each_with_index do |user, index|
    status = ((index + day.day) % 5).zero? ? "Absent" : "Present"
    Attendance.find_or_create_by!(user: user, date: day) { |a| a.status = status }
  end
end

puts "Seeded #{Admin.count} admins, #{User.count} users, #{Attendance.count} attendance records."
puts "Admin login:  rajendramahara088@gmail.com / #{ADMIN_PASSWORD}   (role: Admin)"
puts "User login:   U101 / #{USER_PASSWORD}                           (role: User)"
