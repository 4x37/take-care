class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:landing]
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

      @escalated_calls = base.where(escalation_triggered: true).order(created_at: :desc)
      @recent_calls     = base.order(created_at: :desc).limit(3)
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
