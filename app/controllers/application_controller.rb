class ApplicationController < ActionController::Base
  before_action :authenticate_user!

  private

  def current_practice
    @current_practice ||= current_user.practice
  end
  helper_method :current_practice

  def require_clinic_manager!
    redirect_to dashboard_path, alert: "Not authorized." unless current_user.clinic_manager?
  end
end
