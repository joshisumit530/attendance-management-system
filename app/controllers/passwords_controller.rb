# "Settings": lets the signed-in admin or user change their own password.
class PasswordsController < ApplicationController
  def edit; end

  def update
    if !current_account.authenticate(params[:current_password].to_s)
      fail_with "Current password is incorrect."
    elsif params[:password].blank?
      fail_with "New password can't be blank."
    elsif current_account.update(password: params[:password], password_confirmation: params[:password_confirmation])
      redirect_to root_path, notice: "Password updated."
    else
      fail_with current_account.errors.full_messages.to_sentence
    end
  end

  private

  def fail_with(message)
    flash.now[:alert] = message
    render :edit, status: :unprocessable_entity
  end
end
