class CallWithOutcome < ApplicationRecord
  belongs_to :completed_procedure
  has_many :follow_ups
end
