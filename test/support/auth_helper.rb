module AuthHelper
  def log_in_as_admin(admin = admins(:one), password: "admin123")
    post login_path, params: { login_id: admin.email, password: password, role: "Admin" }
  end

  def log_in_as_user(user = users(:one), password: "password123")
    post login_path, params: { login_id: user.user_code, password: password, role: "User" }
  end
end
