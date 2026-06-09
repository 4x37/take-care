module TwilioHelpers
  extend ActiveSupport::Concern

  included do
    skip_before_action :authenticate_user!
    skip_before_action :verify_authenticity_token
  end

  PAIN_WORDS = {
    "zero" => 0, "one" => 1, "two" => 2, "three" => 3, "four" => 4,
    "five" => 5, "six" => 6, "seven" => 7, "eight" => 8, "nine" => 9, "ten" => 10,
    "零" => 0, "一" => 1, "二" => 2, "三" => 3, "四" => 4,
    "五" => 5, "六" => 6, "七" => 7, "八" => 8, "九" => 9, "十" => 10,
    "cero" => 0, "uno" => 1, "dos" => 2, "tres" => 3, "cuatro" => 4,
    "cinco" => 5, "seis" => 6, "siete" => 7, "ocho" => 8, "nueve" => 9, "diez" => 10
  }.freeze

  private

  def extract_pain_score(speech)
    if (m = speech.match(/\b(\d{1,2})\b/))
      n = m[1].to_i
      return n if n.between?(0, 10)
    end
    PAIN_WORDS.each { |word, num| return num if speech.downcase.include?(word) }
    nil
  end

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
    voice = case language
            when "zh" then "Polly.Zhiyu"
            when "es" then "Polly.Conchita"
            else           "Polly.Olivia-Generative"
            end
    "<Say language=\"#{lang}\" voice=\"#{voice}\">"
  end

  def gather_lang(language)
    " language=\"#{CallScript.say_language(language)}\""
  end

  def render_not_found
    render xml: "<Response><Say>We could not locate your record. Goodbye.</Say><Hangup/></Response>", status: :ok
  end
end
