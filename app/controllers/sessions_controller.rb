class SessionsController < ApplicationController
  skip_before_action :require_login, only: %i[new create]

  def new
    redirect_to root_path if logged_in?
  end

  def create
    account = find_account(params[:role].to_s, params[:login_id].to_s.strip)

    if account&.authenticate(params[:password].to_s)
      reset_session # prevents session fixation
      session[:account_type] = account.is_a?(Admin) ? "admin" : "user"
      session[:account_id] = account.id
      redirect_to root_path, notice: "Welcome, #{account.name}!"
    else
      flash.now[:alert] = "Invalid login ID, password or role."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to login_path, notice: "You have been logged out."
  end

  private

  # Admins log in with their email; users log in with their User ID (or email).
  def find_account(role, login_id)
    return nil if login_id.blank?

    case role
    when "Admin"
      Admin.find_by(email: login_id.downcase)
    when "User"
      User.find_by(user_code: login_id.upcase) || User.find_by(email: login_id.downcase)
    end
  end
end
