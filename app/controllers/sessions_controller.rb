class SessionsController < Devise::SessionsController
  def create
    self.resource = warden.authenticate!(auth_options)

    if resource.active == false
      sign_out resource
      redirect_to new_user_session_path, alert: "Your account has been deactivated."
      return
    end

    set_flash_message!(:notice, :signed_in)
    sign_in(resource_name, resource)
    respond_with resource, location: after_sign_in_path_for(resource)
  end

  private

  def after_sign_in_path_for(resource)
    dashboard_path
  end
end
