class CallsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:retell_webhook]
  before_action :verify_retell_signature, only: [:retell_webhook]
  before_action :set_call, only: [:show]

  def index
    @calls = CallWithOutcome.joins(:completed_procedure)
                            .where(completed_procedures: { practice_id: current_practice.id })
                            .order(started_at: :desc)
  end

  def show
    @follow_up = @call.follow_ups.first
  end

  def retell_webhook
    payload = JSON.parse(request.body.read)
    return head :ok unless payload["event"] == "call_ended"

    call = CallWithOutcome.find_by(retell_call_id: payload["call_id"])
    return head :not_found unless call

    call.update!(
      status: :completed,
      duration_seconds: payload.dig("call", "duration_ms").to_i / 1000,
      recording_url: payload.dig("call", "recording_url"),
      transcript_url: payload.dig("call", "transcript_url"),
      pain_score: payload.dig("call_analysis", "pain_score"),
      bleeding: payload.dig("call_analysis", "bleeding"),
      swelling: payload.dig("call_analysis", "swelling"),
      medication_compliant: payload.dig("call_analysis", "medication_compliant"),
      instructions_understood: payload.dig("call_analysis", "instructions_understood"),
      escalation_reason: payload.dig("call_analysis", "escalation_reason"),
      escalation_triggered: payload.dig("call_analysis", "escalation_triggered")
    )

    if call.escalation_triggered?
      SendEscalationSmsJob.perform_later(call.id)
    end

    GenerateAiSummaryJob.perform_later(call.id)
    call.completed_procedure.update!(status: :completed)

    head :ok
  end

  private

  def set_call
    @call = CallWithOutcome.joins(:completed_procedure)
                           .where(completed_procedures: { practice_id: current_practice.id })
                           .find(params[:id])
  end

  def verify_retell_signature
    signature = request.headers["X-Retell-Signature"]
    expected  = OpenSSL::HMAC.hexdigest("SHA256", ENV.fetch("RETELL_WEBHOOK_SECRET"), request.raw_post)
    head :unauthorized unless ActiveSupport::SecurityUtils.secure_compare(signature.to_s, expected)
  end
end
