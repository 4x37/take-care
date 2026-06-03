class PagesController < ApplicationController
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
end
