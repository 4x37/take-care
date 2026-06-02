class PracticesController < ApplicationController
  before_action :require_clinic_manager!
  before_action :set_practice, only: %i[edit update]

  def new
    @practice = Practice.new
  end

  def create
    @practice = Practice.new(practice_params)
    if @practice.save
      redirect_to new_user_path, notice: "Practice created. Set up your first admin user."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @practice.update(practice_params)
      redirect_to dashboard_path, notice: "Settings updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_practice
    @practice = current_practice
  end

  def practice_params
    params.require(:practice).permit(
      :name, :display_name, :contact_email, :phone_number,
      :region, :timezone, :call_window_start, :call_window_end,
      :consent_confirmed, :terms_accepted_at, :ai_disclaimer_accepted
    )
  end
end
