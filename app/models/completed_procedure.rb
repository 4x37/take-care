class CompletedProcedure < ApplicationRecord
  belongs_to :practice
  belongs_to :patient
  has_many :call_with_outcomes
end
