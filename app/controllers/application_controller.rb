class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!
  layout :layout_by_resource

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    redirect_to root_path, alert: "You are not authorized to perform this action."
  end

  def layout_by_resource
    devise_controller? ? "devise" : "application"
  end

  def current_practice
    @current_practice ||= current_user.practice
  end
  helper_method :current_practice

  def require_clinic_manager!
    redirect_to root_path, alert: "Not authorized." unless current_user.clinic_manager?
  end

  def after_sign_in_path_for(resource)
    dashboard_path
  end

  def after_sign_up_path_for(resource)
    new_practices_path
  end

  def after_sign_out_path_for(resource_or_scope)
    new_user_session_path
  end
end
