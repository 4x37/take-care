class Practice < ApplicationRecord
  has_many :completed_procedures
  has_many :patients, through: :completed_procedures
end
