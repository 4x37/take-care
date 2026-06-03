class PagesController < ApplicationController
  def home
    @escalated_calls = if current_practice
      CallWithOutcome
        .joins(completed_procedure: :patient)
        .where(escalation_triggered: true, completed_procedures: { practice_id: current_practice.id })
        .includes(completed_procedure: :patient)
        .order(created_at: :desc)
    else
      CallWithOutcome.none
    end
  end
end
