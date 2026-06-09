class FollowUpsController < ApplicationController
  def create
    call = CallWithOutcome.joins(:completed_procedure)
                          .where(completed_procedures: { practice_id: current_practice.id })
                          .find(params[:call_with_outcome_id])

    follow_up = FollowUp.find_or_initialize_by(call_with_outcome: call)
    authorize follow_up
    follow_up.patient_id  = call.completed_procedure.patient_id
    follow_up.user_id     = current_user.id
    follow_up.followed_up = true
    follow_up.save!
    call.update!(status: :followed_up)

    redirect_to call_with_outcomes_path(status: "escalated")
  end

  def update
    follow_up = FollowUp.joins(call_with_outcome: :completed_procedure)
                        .where(completed_procedures: { practice_id: current_practice.id })
                        .find(params[:id])
    authorize follow_up

    follow_up.update!(followed_up: true, user_id: current_user.id)
    follow_up.call_with_outcome.update!(status: :followed_up)

    redirect_back fallback_location: escalations_call_with_outcomes_path
  end
end
