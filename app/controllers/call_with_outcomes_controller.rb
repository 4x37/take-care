class CallWithOutcomesController < ApplicationController
  def index
    @days       = [1, 3, 7].include?(params[:days].to_i) ? params[:days].to_i : 3
    date_range  = (Date.today - (@days - 1).days)..Date.today

    base_calls = CallWithOutcome
      .joins(completed_procedure: :patient)
      .where(completed_procedures: { practice_id: current_practice.id, procedure_date: date_range })

    @total_count        = base_calls.count
    @scheduled_count    = base_calls.where(status: :call_scheduled).count
    @patient_fine_count = base_calls.where(status: :patient_fine).count
    @no_answer_count    = base_calls.where(status: :no_answer).count
    @escalated_count    = base_calls.where(status: :escalated).count
    @top_escalation     = base_calls.where(status: :escalated)
                                    .includes(completed_procedure: :patient)
                                    .order(created_at: :desc).first

    @procedures = pipeline_procedures.where(procedure_date: date_range)
    @procedures = @procedures.where(language: params[:language]) if params[:language].present?
    @procedures = filter_by_status(@procedures) if params[:status].present?
    @new_procedure = CompletedProcedure.new
  end
  def escalations
    authorize CallWithOutcome, :escalations?
    @sort = params[:sort] || "time_open"
    @escalations = escalated_calls.then do |scope|
      case @sort
      when "pain_score"     then scope.reorder(pain_score: :desc, created_at: :asc)
      when "pain_score_asc" then scope.reorder(pain_score: :asc,  created_at: :asc)
      else                       scope.reorder(created_at: :asc)
      end
    end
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
