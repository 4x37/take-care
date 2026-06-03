class FollowUp < ApplicationRecord
  belongs_to :call_with_outcome
  belongs_to :patient
  belongs_to :user, optional: true
end
