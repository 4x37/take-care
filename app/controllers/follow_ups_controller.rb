class FollowUpsController < ApplicationController
  before_action :set_follow_up, only: [:show, :update]

  def index
    base = FollowUp.joins(call_with_outcome: :completed_procedure)
                   .where(completed_procedures: { practice_id: current_practice.id })

    @unresolved = base.where(followed_up: [false, nil]).order(:created_at)
    @resolved   = base.where(followed_up: true).order(resolved_at: :desc)

    cutoff = 24.hours.ago
    @overdue_ids = @unresolved.where("follow_ups.created_at < ?", cutoff).pluck(:id).to_set
  end

  def show
    @call = @follow_up.call_with_outcome
  end

  def update
    if @follow_up.update(follow_up_params.merge(resolved_at: Time.current, resolved_by_id: current_user.id, followed_up: true))
      redirect_to follow_ups_path, notice: "Escalation resolved."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def set_follow_up
    @follow_up = FollowUp.joins(call_with_outcome: :completed_procedure)
                         .where(completed_procedures: { practice_id: current_practice.id })
                         .find(params[:id])
  end

  def follow_up_params
    params.require(:follow_up).permit(:resolution_notes, :patient_contacted)
  end
end
