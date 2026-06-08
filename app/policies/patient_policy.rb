class PatientPolicy < ApplicationPolicy
  def show?
    in_practice?
  end

  def update?
    in_practice?
  end

  def create?
    true
  end

  private

  def in_practice?
    record.practice_id == user.practice_id ||
      record.completed_procedures.exists?(practice_id: user.practice_id)
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(practice_id: user.practice_id)
    end
  end
end
