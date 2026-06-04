class PatientsController < ApplicationController
  before_action :authenticate_user!

  def show
    @patient = Patient.includes(completed_procedures: :call_with_outcomes)
                      .find(params[:id])
    authorize @patient
    @procedures = @patient.completed_procedures
                          .includes(:call_with_outcomes)
                          .order(procedure_date: :desc)
    @latest_procedure = @procedures.first
    @latest_call = @procedures.flat_map(&:call_with_outcomes).max_by(&:created_at)
  end
end
