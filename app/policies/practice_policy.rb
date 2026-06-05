class PracticePolicy < ApplicationPolicy
  def edit?
    record.id == user.practice_id
  end

  def update?
    edit?
  end
end
