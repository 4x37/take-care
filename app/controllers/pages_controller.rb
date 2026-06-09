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

      @escalated_calls       = base.where(status: :escalated).order(created_at: :desc)
      @no_answer_calls       = base.where(status: :no_answer).order(created_at: :desc)
      @recent_calls          = base.where(status: [:patient_fine, :escalated, :no_answer])
                                   .order(started_at: :desc).limit(5)
      @scheduled_calls       = base.where(status: :call_scheduled).order(created_at: :desc).limit(3)
      @scheduled_calls_count = base.where(status: :call_scheduled).count

      @pending_procedures_count = current_practice.completed_procedures
                                                  .left_joins(:call_with_outcomes)
                                                  .where(call_with_outcomes: { id: nil })
                                                  .count

      @csv_uploaded_today = current_practice.completed_procedures
                                            .where(imported_via_csv: true, created_at: Time.current.beginning_of_day..)
                                            .exists?

      weekly = base.where(created_at: 7.days.ago..).where.not(status: :call_scheduled)
      @weekly_fine_count      = weekly.where(status: :patient_fine).count
      @weekly_escalated_count = weekly.where(status: :escalated).count
      @weekly_total_count     = weekly.count
    else
      @escalated_calls          = CallWithOutcome.none
      @no_answer_calls          = CallWithOutcome.none
      @recent_calls             = CallWithOutcome.none
      @scheduled_calls          = CallWithOutcome.none
      @scheduled_calls_count    = 0
      @pending_procedures_count = 0
      @csv_uploaded_today       = false
      @weekly_fine_count        = 0
      @weekly_escalated_count   = 0
      @weekly_total_count       = 0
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
