class Practice < ApplicationRecord
has_many :patients, through: :completed_procedure
has_many :completed_procedures
end
