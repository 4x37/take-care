class CallWithOutcomesController < ApplicationController
  def index
    # if params[:status] == "escalated"
    #   @escalations = escalated_calls
    #   render :escalations and return
    # end

    @procedures = pipeline_procedures
    @procedures = @procedures.where(language: params[:language]) if params[:language].present?
    @procedures = filter_by_status(@procedures) if params[:status].present?
    @total_count = @procedures.count
    @new_procedure = CompletedProcedure.new
  end
 def escalations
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
      .includes(completed_procedure: :patient)
      .order(created_at: :desc)
  end

  def pipeline_procedures
    current_practice.completed_procedures
                    .joins(:call_with_outcomes)
                    .includes(:patient, call_with_outcomes: :follow_ups)
                    .order(procedure_date: :desc)
  end

  def filter_by_status(scope)
    status_value = { "call_scheduled" => 0, "no_answer" => 1, "patient_fine" => 2, "escalated" => 3 }[params[:status]]
    return scope unless status_value

    scope.joins(:call_with_outcomes).where(call_with_outcomes: { status: status_value })
  end
end
