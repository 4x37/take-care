class PatientPolicy < ApplicationPolicy
  def show?
    record.practice_id == user.practice_id
  end

  def create?
    true
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(practice_id: user.practice_id)
    end
  end
end
