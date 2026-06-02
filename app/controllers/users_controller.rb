class UsersController < ApplicationController
  before_action :require_clinic_manager!
  before_action :set_user, only: [:destroy]

  def index
    @users = current_practice.users.where(active: true)
  end

  def new
    @user = User.new
  end

  def create
    @user = User.invite!(user_params.merge(practice: current_practice), current_user)
    if @user.errors.empty?
      redirect_to users_path, notice: "Invitation sent to #{@user.email}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @user.update!(active: false)
    @user.user_sessions.destroy_all if @user.respond_to?(:user_sessions)
    redirect_to users_path, notice: "User deactivated."
  end

  private

  def set_user
    @user = current_practice.users.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:email, :role)
  end
end
