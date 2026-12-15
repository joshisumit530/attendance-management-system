class UsersController < ApplicationController
  before_action :require_admin
  before_action :set_user, only: %i[edit update destroy]

  def index
    @query = params[:q].to_s
    @users = User.search(@query).order(:name)
  end

  def new
    @user = User.new(role: "Student")
  end

  def create
    @user = User.new(user_params)

    if @user.save
      redirect_to users_path, notice: "User added successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @user.update(user_params)
      redirect_to users_path, notice: "User updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    redirect_to users_path, notice: "User and their attendance records were deleted."
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:user_code, :name, :email, :phone, :role, :password, :password_confirmation)
  end
end
