class CompletedProcedurePolicy < ApplicationPolicy
  def index?      = true
  def new?        = true
  def create?     = true
  def destroy?    = record.practice_id == user.practice_id
  def confirm_one? = record.practice_id == user.practice_id
  def confirm_all? = true
  def cancel_all?  = true
  def bulk_import? = true

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(practice_id: user.practice_id)
    end
  end
end
