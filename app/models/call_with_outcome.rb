class CallWithOutcome < ApplicationRecord
  belongs_to :completed_procedure
  has_many :follow_ups, dependent: :destroy

  enum :status, { call_scheduled: 0, no_answer: 1, patient_fine: 2, escalated: 3, followed_up: 4 }

  after_save :create_follow_up_if_escalated
  after_save :notify_slack_if_escalated

  private

  def create_follow_up_if_escalated
    return unless saved_change_to_status? && escalated?
    return if follow_ups.exists?

    follow_ups.create!(
      patient_id: completed_procedure.patient_id,
      followed_up: false
    )
  end

  def notify_slack_if_escalated
    return unless saved_change_to_status? && escalated?

    SlackEscalationNotifier.call(self)
  end
end
