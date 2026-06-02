class CompletedProceduresController < ApplicationController
  before_action :set_procedure, only: [:show, :destroy]

  def index
    @completed_procedures = current_practice.completed_procedures
                                            .where(procedure_date: Date.current)
                                            .includes(:patient, :call_with_outcomes)
                                            .order(:created_at)
  end

  def new
    @completed_procedure = CompletedProcedure.new
  end

  def create
    @completed_procedure = current_practice.completed_procedures.build(procedure_params)
    if @completed_procedure.save
      redirect_to completed_procedures_path, notice: "Patient added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def import
    file = params[:file]
    return redirect_to completed_procedures_path, alert: "Please select a CSV file." if file.blank?

    results = CsvImportService.new(file, current_practice).call
    @valid_count   = results[:valid].count
    @invalid_rows  = results[:invalid]

    if @invalid_rows.empty?
      redirect_to completed_procedures_path, notice: "#{@valid_count} patients imported."
    else
      flash.now[:alert] = "#{@invalid_rows.count} rows had errors and were skipped."
      render :import_results, status: :unprocessable_entity
    end
  end

  def show
  end

  def destroy
    practice = current_practice
    window_start = practice.call_window_start
    if window_start && Time.current.strftime("%H:%M") >= window_start.strftime("%H:%M")
      redirect_to completed_procedures_path, alert: "Cannot remove a patient after the call window has started."
    else
      @completed_procedure.destroy
      redirect_to completed_procedures_path, notice: "Patient removed from queue."
    end
  end

  private

  def set_procedure
    @completed_procedure = current_practice.completed_procedures.find(params[:id])
  end

  def procedure_params
    params.require(:completed_procedure).permit(
      :procedure_date, :procedure_name, :procedure_code,
      :language, :patient_phone_number,
      patient_attributes: [:name, :phone_number, :language, :opt_in]
    )
  end
end
