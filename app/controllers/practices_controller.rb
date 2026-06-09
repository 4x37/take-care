class PracticesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:new, :create]
  after_action :verify_authorized, except: %i[new create]
  layout :pick_layout

  def new
    @practice = Practice.new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    @practice = Practice.new(practice_params)

    ActiveRecord::Base.transaction do
      @practice.save!
      @user.practice = @practice
      @user.clinic_manager = true
      @user.save!
    end

    sign_in(:user, @user)
    redirect_to dashboard_path, notice: "Welcome to Take Care!"
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end

  def edit
    @practice = current_practice
    authorize @practice
  end

  def update
    @practice = current_practice
    authorize @practice
    if @practice.update(practice_params)
      redirect_to edit_practices_path, notice: "Settings saved."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def pick_layout
    action_name.in?(%w[new create]) ? "practices" : "application"
  end

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation)
  end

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
