require "csv"

class CompletedProcedure < ApplicationRecord
  belongs_to :practice
  belongs_to :patient
  has_many :call_with_outcomes, dependent: :destroy

  after_create :schedule_follow_up_call

  def self.import_from_csv(file, practice)
    success_count = 0
    error_count   = 0

    CSV.foreach(file.path, headers: true, header_converters: :symbol) do |row|
      patient = find_or_create_patient(row, practice)

      if patient.persisted?
        procedure = create(
          patient:              patient,
          practice:             practice,
          procedure_code:       row[:procedure_code],
          procedure_date:       row[:procedure_date],
          language:             row[:language],
          patient_phone_number: row[:mobile]
        )
        procedure.persisted? ? success_count += 1 : error_count += 1
      else
        error_count += 1
      end
    end

    { success: success_count, errors: error_count }
  end

  private

  def schedule_follow_up_call
    call_time = compute_call_scheduled_at(procedure_date, practice)

    if call_time < Time.current
      Rails.logger.warn "CompletedProcedure #{id}: scheduled call time is in the past — skipping auto-schedule"
      return
    end

    update_column(:call_scheduled_at, call_time)
    InitiateCallJob.set(wait_until: call_time).perform_later(id)
  end

  def compute_call_scheduled_at(procedure_date, practice)
    Time.use_zone(practice.timezone) do
      call_date = procedure_date + 1.day
      Time.zone.local(
        call_date.year,
        call_date.month,
        call_date.day,
        practice.call_window_start.hour,
        practice.call_window_start.min
      )
    end
  end

  private_class_method def self.find_or_create_patient(row, practice)
    Patient.find_or_create_by(phone_number: row[:mobile], practice: practice) do |p|
      p.first_name    = row[:first_name]
      p.last_name     = row[:last_name]
      p.date_of_birth = row[:date_of_birth]
      p.language      = row[:language]
    end
  end
end
