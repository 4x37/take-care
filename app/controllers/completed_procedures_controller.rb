class CompletedProceduresController < ApplicationController
  def create
    patient = find_or_build_patient
    patient.save!

    @procedure = build_procedure(patient)

    if @procedure.save
      redirect_to call_with_outcomes_path, notice: "Patient added to today's pipeline."
    else
      redirect_to call_with_outcomes_path,
                  alert: "Could not add patient: #{@procedure.errors.full_messages.to_sentence}"
    end
  end

  def destroy
    @procedure = current_practice.completed_procedures.find(params[:id])
    @procedure.destroy
    redirect_to call_with_outcomes_path, notice: "Patient removed from pipeline."
  end

  private

  def find_or_build_patient
    patient = Patient.find_or_initialize_by(
      phone_number: procedure_params[:patient_phone_number]
    )
    if patient.new_record?
      patient.practice_id = current_practice.id
      patient.name     = procedure_params[:patient_name]
      patient.language = procedure_params[:language]
    end
    patient
  end

  def build_procedure(patient)
    current_practice.completed_procedures.build(
      patient: patient,
      procedure_name: procedure_params[:procedure_name],
      procedure_date: Date.today,
      language: procedure_params[:language],
      patient_phone_number: procedure_params[:patient_phone_number]
    )
  end

  def procedure_params
    params.require(:completed_procedure).permit(
      :patient_name, :patient_phone_number, :procedure_name, :language
    )
  end
end
