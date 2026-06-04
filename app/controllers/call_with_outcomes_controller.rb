class CallWithOutcomesController < ApplicationController
  def index
    authorize CallWithOutcome
    # if params[:status] == "escalated"
    #   @escalations = escalated_calls
    #   render :escalations and return
    # end

    @days = [1, 3, 7].include?(params[:days].to_i) ? params[:days].to_i : 3
    @procedures = pipeline_procedures.where(procedure_date: (Date.today - (@days - 1).days)..Date.today)
    @procedures = @procedures.where(language: params[:language]) if params[:language].present?
    @procedures = filter_by_status(@procedures) if params[:status].present?
    @total_count = @procedures.count
    @new_procedure = CompletedProcedure.new
  end
  def escalations
    authorize CallWithOutcome, :escalations?
    @escalations = escalated_calls
  end
  def show
  end

  private

  def escalated_calls
    CallWithOutcome
      .where(status: :escalated)
      .joins(completed_procedure: :patient)
      .where(completed_procedures: { practice_id: current_practice.id })
      .includes(completed_procedure: :patient, follow_ups: [])
      .order(created_at: :desc)
  end

  def pipeline_procedures
    current_practice.completed_procedures
                    .joins(:call_with_outcomes)
                    .includes(:patient, call_with_outcomes: :follow_ups)
                    .order(procedure_date: :desc)
  end

  def filter_by_status(scope)
    statuses = { "call_scheduled" => 0, "no_answer" => 1, "patient_fine" => 2, "escalated" => 3, "followed_up" => 4 }
    status_value = statuses[params[:status]]
    return scope unless status_value

    scope.joins(:call_with_outcomes).where(call_with_outcomes: { status: status_value })
  end
end
