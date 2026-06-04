class Practice < ApplicationRecord
  has_many :completed_procedures
  has_many :patients, through: :completed_procedures
  validates :consent_confirmed, acceptance: true
  validates :ai_disclaimer_accepted, acceptance: true
  validates :name, presence: true
  attr_accessor :terms_accepted
end
