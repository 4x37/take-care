class FollowUpsController < ApplicationController
  def create
    call = CallWithOutcome.joins(:completed_procedure)
                          .where(completed_procedures: { practice_id: current_practice.id })
                          .find(params[:call_with_outcome_id])

    follow_up = FollowUp.find_or_initialize_by(call_with_outcome: call)
    follow_up.patient_id  = call.completed_procedure.patient_id
    follow_up.user_id     = current_user.id
    follow_up.followed_up = true
    follow_up.save!

    redirect_to call_with_outcomes_path
  end
end
