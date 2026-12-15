class ApplicationController < ActionController::Base
  helper_method :current_account, :admin?, :logged_in?

  before_action :require_login

  private

  # The signed-in Admin or User record (the two account types live in separate tables).
  def current_account
    return @current_account if defined?(@current_account)

    @current_account =
      case session[:account_type]
      when "admin" then Admin.find_by(id: session[:account_id])
      when "user" then User.find_by(id: session[:account_id])
      end
  end

  def admin?
    current_account.is_a?(Admin)
  end

  def logged_in?
    !current_account.nil?
  end

  def require_login
    return if logged_in?

    redirect_to login_path, alert: "Please log in to continue."
  end

  def require_admin
    return if admin?

    redirect_to root_path, alert: "Only an admin can access that page."
  end

  def parse_date(value)
    Date.iso8601(value.to_s)
  rescue Date::Error
    nil
  end
end
