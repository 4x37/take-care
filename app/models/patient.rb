class Patient < ApplicationRecord
  has_many :completed_procedures
  has_many :follow_ups
end
