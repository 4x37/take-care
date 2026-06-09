class Users::RegistrationsController < Devise::RegistrationsController
  before_action :require_clinic_manager!, only: [:update, :edit]

  private

  def require_clinic_manager!
    unless current_user&.clinic_manager?
      redirect_to edit_practices_path, alert: "Staff members cannot change account credentials."
    end
  end
end
