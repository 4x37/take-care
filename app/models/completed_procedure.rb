class CompletedProcedure < ApplicationRecord
  belongs_to :practice
  belongs_to :patient
end
