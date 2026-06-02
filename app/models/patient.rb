class Patient < ApplicationRecord
  belongs_to :practice
  has_many :completed_procedures
  has_many :follow_ups
end
