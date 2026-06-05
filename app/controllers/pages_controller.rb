class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:landing]
  after_action :verify_authorized, except: [:landing, :home]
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

  private

  def pick_layout
    action_name == 'landing' ? 'landing' : 'application'
  end
end
