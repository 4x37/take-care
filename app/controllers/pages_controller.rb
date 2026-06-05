class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:landing]
  after_action :verify_authorized, except: [:landing, :home, :history]
  layout :pick_layout

  def landing
    redirect_to dashboard_path if user_signed_in?
  end

  def home
    if current_practice
      base = CallWithOutcome
               .joins(completed_procedure: :patient)
               .where(completed_procedures: { practice_id: current_practice.id })
               .includes(completed_procedure: :patient)

      @escalated_calls = base.where(status: :escalated).order(created_at: :desc)
      @recent_calls      = base.where(status: :patient_fine).order(started_at: :desc).limit(3)
      @scheduled_calls   = base.where(status: :call_scheduled).order(created_at: :desc).limit(3)

      weekly = base.where(created_at: 7.days.ago..).where.not(status: :call_scheduled)
      @weekly_fine_count      = weekly.where(status: :patient_fine).count
      @weekly_escalated_count = weekly.where(status: :escalated).count
      @weekly_total_count     = weekly.count
    else
      @escalated_calls = CallWithOutcome.none
      @recent_calls     = CallWithOutcome.none
    end
  end

  def history
    per_page = 25
    @current_page = [params[:page].to_i, 1].max

    base = CallWithOutcome
      .joins(completed_procedure: :patient)
      .includes(:follow_ups, completed_procedure: :patient)
      .where(completed_procedures: { practice_id: current_practice.id })
      .where.not(status: :call_scheduled)
      .order(created_at: :desc)

    if params[:query].present?
      q = "%#{params[:query].downcase}%"
      base = base.where(
        "LOWER(patients.first_name) LIKE :q OR LOWER(patients.last_name) LIKE :q OR LOWER(patients.first_name || ' ' || patients.last_name) LIKE :q",
        q: q
      )
    end

    if params[:language].present?
      base = base.where("LOWER(call_with_outcomes.language) LIKE ?", "#{params[:language].downcase}%")
    end

    if params[:range].present?
      days = { "7" => 7, "30" => 30, "90" => 90 }[params[:range]]
      base = base.where(created_at: days.days.ago..) if days
    end

    @total_count = base.count
    @total_pages = [(@total_count.to_f / per_page).ceil, 1].max
    @calls       = base.limit(per_page).offset((@current_page - 1) * per_page)
  end

  private

  def pick_layout
    action_name == 'landing' ? 'landing' : 'application'
  end
end
