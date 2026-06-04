class PracticesController < ApplicationController
  layout "practices" 
  def new
    @practice = Practice.new
  end

  def create
    @practice = Practice.new(practice_params)
    @practice.terms_accepted = params[:practice][:terms_accepted]
    if @practice.save
      current_user.update(practice: @practice)
      sign_out current_user
      redirect_to new_user_session_path, notice: "Setup complete. Please log in."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def practice_params
    permitted = params.require(:practice).permit(
      :name, :region, :timezone,
      :contact_email, :display_name, :phone_number,
      :call_window_start, :call_window_end,
      :consent_confirmed, :ai_disclaimer_accepted,
      :terms_accepted
    )
    if permitted.delete(:terms_accepted) == "1"
      permitted[:terms_accepted_at] = Time.current
    end
    permitted
  end
end
