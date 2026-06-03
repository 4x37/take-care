class CallWithOutcomesController < ApplicationController
  def index
    @procedures = current_practice.completed_procedures
                                  .joins(:call_with_outcomes)
                                  .includes(:patient, call_with_outcomes: :follow_ups)
                                  .order(procedure_date: :desc)

    @procedures = @procedures.where(language: params[:language]) if params[:language].present?

    if params[:status].present?
      status_value = { "call_scheduled" => 0, "no_answer" => 1, "patient_fine" => 2, "escalated" => 3 }[params[:status]]
      if status_value
        @procedures = @procedures.joins(:call_with_outcomes)
                                 .where(call_with_outcomes: { status: status_value })
      end
    end

    @total_count = @procedures.count
    @new_procedure = CompletedProcedure.new
  end

  def show
  end
end
