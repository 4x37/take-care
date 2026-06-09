class CompletedProceduresController < ApplicationController
  # Manual trigger — bypasses the 24hr schedule for retries or same-day urgent calls
  def call
    completed_procedure = CompletedProcedure.find(params[:id])
    InitiateCallJob.perform_later(completed_procedure.id)
    redirect_to completed_procedures_path,
                notice: "Manual call queued for #{completed_procedure.patient.first_name} #{completed_procedure.patient.last_name}."
  end

  def new
    authorize CompletedProcedure
    @procedure = CompletedProcedure.new
  end

  def create
    authorize CompletedProcedure

    unless procedure_params[:opt_in] == "1"
      redirect_to call_with_outcomes_path, alert: "Patient must consent to follow-up calls."
      return
    end

    patient = find_or_build_patient
    patient.save!

    @procedure = build_procedure(patient)

    if @procedure.save
      CallWithOutcome.create!(
        completed_procedure: @procedure,
        status: :call_scheduled,
        language: @procedure.language,
        attempt_number: 1
      )
      redirect_to call_with_outcomes_path, notice: "Patient added to pipeline."
    else
      redirect_to call_with_outcomes_path,
                  alert: "Could not add patient: #{@procedure.errors.full_messages.to_sentence}"
    end
  end

  def destroy
    @procedure = current_practice.completed_procedures.find(params[:id])
    authorize @procedure
    @procedure.destroy
    redirect_to call_with_outcomes_path, notice: "Patient removed from pipeline."
  end
  
  def index
    authorize CompletedProcedure
    @completed_procedures = CompletedProcedure
      .includes(:patient)
      .left_joins(:call_with_outcomes)
      .where(call_with_outcomes: { id: nil })
      .where(practice: current_practice)
      .order(procedure_date: :desc)
  end

  def confirm_one
    procedure = current_practice.completed_procedures.find(params[:id])
    authorize procedure, :confirm_one?
    CallWithOutcome.create!(
      completed_procedure: procedure,
      status: :call_scheduled,
      language: procedure.language,
      attempt_number: 1
    )
    redirect_to completed_procedures_path,
                notice: "#{procedure.patient.first_name} #{procedure.patient.last_name} confirmed and added to the pipeline."
  end

  def confirm_all
    authorize CompletedProcedure, :confirm_all?
    unconfirmed = CompletedProcedure
      .where(practice: current_practice)
      .left_joins(:call_with_outcomes)
      .where(call_with_outcomes: { id: nil })

    count = 0
    unconfirmed.each do |procedure|
      CallWithOutcome.create(
        completed_procedure: procedure,
        status: 0,
        language: procedure.language,
        attempt_number: 0
      )
      count += 1
    end

    redirect_to completed_procedures_path,
                notice: "#{count} procedure(s) confirmed and added to the call pipeline."
  end

  def cancel_all
    authorize CompletedProcedure, :cancel_all?
    count = CompletedProcedure
      .where(practice: current_practice)
      .left_joins(:call_with_outcomes)
      .where(call_with_outcomes: { id: nil })
      .destroy_all
      .size

    redirect_to completed_procedures_path,
                notice: "#{count} procedure(s) removed."
  end

  def bulk_import
    authorize CompletedProcedure, :bulk_import?
    file = params[:file]

    if file.blank?
      redirect_to completed_procedures_path, alert: "Please select a CSV file before uploading."
      return
    end

    unless file.content_type == "text/csv" || file.original_filename.ends_with?(".csv")
      redirect_to completed_procedures_path, alert: "File must be a CSV."
      return
    end

    results = CompletedProcedure.import_from_csv(file, current_practice)

    if results[:errors].zero?
      redirect_to completed_procedures_path, notice: "Successfully imported #{results[:success]} procedure(s)."
    else
      redirect_to completed_procedures_path, alert: "Imported #{results[:success]} procedure(s) with #{results[:errors]} error(s). Check that all rows have valid data."
    end
  end
  
    private

  def find_or_build_patient
    patient = Patient.find_or_initialize_by(
      phone_number: procedure_params[:patient_phone_number]
    )
    if patient.new_record?
      patient.practice_id = current_practice.id
      patient.first_name    = procedure_params[:first_name]
      patient.last_name     = procedure_params[:last_name]
      patient.date_of_birth = procedure_params[:date_of_birth]
      patient.opt_in        = procedure_params[:opt_in] == "1"
      patient.language      = procedure_params[:language]
    end
    patient
  end

  def build_procedure(patient)
    current_practice.completed_procedures.build(
      patient:              patient,
      procedure_name:       procedure_params[:procedure_name],
      procedure_code:       procedure_params[:procedure_code],
      procedure_date:       procedure_params[:procedure_date].presence || Date.today,
      language:             procedure_params[:language],
      patient_phone_number: procedure_params[:patient_phone_number]
    )
  end

  def procedure_params
    params.require(:completed_procedure).permit(
      :first_name, :last_name, :date_of_birth, :opt_in,
      :patient_phone_number, :language,
      :procedure_name, :procedure_code, :procedure_date
    )
  end 
end
