class CallWithOutcome < ApplicationRecord
  belongs_to :completed_procedure
  has_many :follow_ups

  enum :status, { call_scheduled: 0, no_answer: 1, patient_fine: 2, escalated: 3 }
end
