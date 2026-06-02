class DashboardController < ApplicationController
  def index
    today = Date.current
    procedures = current_practice.completed_procedures.where(procedure_date: today)
                                 .includes(:call_with_outcomes)

    @stats = {
      pending:   procedures.count { |p| p.status == "pending" },
      calling:   procedures.count { |p| p.status == "calling" },
      completed: procedures.count { |p| p.status == "completed" },
      escalated: procedures.count { |p| p.status == "escalated" },
      no_answer: procedures.count { |p| p.status == "no_answer" }
    }

    @unresolved_follow_ups = FollowUp.joins(call_with_outcome: :completed_procedure)
                                     .where(completed_procedures: { practice_id: current_practice.id })
                                     .where(followed_up: [false, nil])

    @calls_today = CallWithOutcome.joins(:completed_procedure)
                                  .where(completed_procedures: { practice_id: current_practice.id, procedure_date: today })
                                  .order(:started_at)
  end
end
