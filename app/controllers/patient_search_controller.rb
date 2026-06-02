class PatientSearchController < ApplicationController
  def search
    query = params[:q].to_s.strip
    @patients = []
    @calls_by_patient = {}

    if query.length >= 2
      @patients = Patient.joins(:completed_procedures)
                         .where(completed_procedures: { practice_id: current_practice.id })
                         .where("patients.name ILIKE :q OR patients.phone_number ILIKE :q", q: "%#{query}%")
                         .distinct

      @calls_by_patient = @patients.each_with_object({}) do |patient, hash|
        hash[patient.id] = CallWithOutcome.joins(:completed_procedure)
                                          .where(completed_procedures: {
                                            practice_id: current_practice.id,
                                            patient_id:  patient.id
                                          })
                                          .order(started_at: :desc)
      end
    end
  end
end
