class CallWithOutcomesController < ApplicationController
  def index
    practice = current_practice || Practice.first
    @procedures = practice.completed_procedures
                                  .includes(:patient, :call_with_outcomes)
                                  .where(procedure_date: Date.today)
                                  .order(:created_at)

    @procedures = @procedures.where(language: params[:language]) if params[:language].present?

    if params[:status].present?
      status_value = { "scheduled" => 0, "in_progress" => 1, "completed" => 2, "rescheduled" => 3 }[params[:status]]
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
