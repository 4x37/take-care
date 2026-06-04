class CallWithOutcomePolicy < ApplicationPolicy
  def index?       = true
  def escalations? = true

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.joins(:completed_procedure)
           .where(completed_procedures: { practice_id: user.practice_id })
    end
  end
end
