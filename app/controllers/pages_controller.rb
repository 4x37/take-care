class PagesController < ApplicationController
  def home
    if current_practice
      base = CallWithOutcome
               .joins(completed_procedure: :patient)
               .where(completed_procedures: { practice_id: current_practice.id })
               .includes(completed_procedure: :patient)

      @escalated_calls = base.where(status: :escalated).order(created_at: :desc)
      @recent_calls      = base.where(status: :patient_fine).order(started_at: :desc).limit(3)
      @scheduled_calls   = base.where(status: :call_scheduled).order(created_at: :desc).limit(3)
    else
      @escalated_calls = CallWithOutcome.none
      @recent_calls     = CallWithOutcome.none
    end
  end
end
