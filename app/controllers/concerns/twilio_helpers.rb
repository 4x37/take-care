module TwilioHelpers
  extend ActiveSupport::Concern

  included do
    skip_before_action :authenticate_user!
    skip_before_action :verify_authenticity_token
  end

  private

  def base
    request.base_url
  end

  def latest_call(procedure)
    procedure.call_with_outcomes.order(created_at: :desc).first
  end

  def escalate!(attrs, call, reason)
    attrs[:status]               = :escalated
    attrs[:escalation_triggered] = true
    existing                     = call.escalation_reason.presence
    attrs[:escalation_reason]    = [existing, reason].compact.join("; ")
  end

  def say_open(language)
    lang  = CallScript.say_language(language)
    voice = language == "zh" ? "Polly.Zhiyu" : "Polly.Olivia-Generative"
    "<Say language=\"#{lang}\" voice=\"#{voice}\">"
  end

  def gather_lang(language)
    " language=\"#{CallScript.say_language(language)}\""
  end

  def render_not_found
    render xml: "<Response><Say>We could not locate your record. Goodbye.</Say><Hangup/></Response>", status: :ok
  end
end
