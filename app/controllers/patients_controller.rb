class PatientsController < ApplicationController
  before_action :authenticate_user!

  def index
    @patients = policy_scope(Patient).order(:last_name, :first_name)
    if params[:query].present?
      q = "%#{params[:query].downcase}%"
      @patients = @patients.where(
        "LOWER(first_name) LIKE :q OR LOWER(last_name) LIKE :q OR LOWER(first_name || ' ' || last_name) LIKE :q",
        q: q
      )
    end
  end

  def create
    @patient = Patient.new(patient_params.merge(practice_id: current_user.practice_id))
    authorize @patient
    if @patient.save
      redirect_to patients_path, notice: "Patient added successfully."
    else
      redirect_to patients_path, alert: "Could not add patient: #{@patient.errors.full_messages.to_sentence}"
    end
  end

  def update
    @patient = Patient.find(params[:id])
    authorize @patient
    if @patient.update(patient_edit_params)
      redirect_to patient_path(@patient), notice: "Patient updated."
    else
      redirect_to patient_path(@patient), alert: "Could not update patient: #{@patient.errors.full_messages.to_sentence}"
    end
  end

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

  private

  def patient_params
    params.require(:patient).permit(:first_name, :last_name, :phone_number, :date_of_birth, :language, :opt_in)
  end

  def patient_edit_params
    params.require(:patient).permit(:first_name, :last_name, :phone_number, :language, :opt_in)
  end
end
