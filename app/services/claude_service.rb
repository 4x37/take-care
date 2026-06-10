require "net/http"
require "uri"
require "json"

class ClaudeService
  API_URL = "https://api.anthropic.com/v1/messages"
  MODEL   = "claude-haiku-4-5-20251001"
  MAX_TOKENS = 300

  # Given a completed_procedure, a call_with_outcome, and the patient's latest
  # speech, returns Claude's next response as a plain string.
  # history is an array of {role:, content:} hashes already stored on the call.
  def self.chat(procedure:, call:, patient_message:)
    history = (call&.conversation_history || []).dup

    history << { "role" => "user", "content" => patient_message }

    body = {
      model: MODEL,
      max_tokens: MAX_TOKENS,
      system: system_prompt(procedure, call),
      messages: history
    }

    uri     = URI(API_URL)
    request = Net::HTTP::Post.new(uri)
    request["x-api-key"]         = ENV.fetch("ANTHROPIC_API_KEY")
    request["anthropic-version"] = "2023-06-01"
    request["content-type"]      = "application/json"
    request.body = JSON.generate(body)

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 25) do |http|
      http.request(request)
    end

    unless response.is_a?(Net::HTTPSuccess)
      raise "Claude API error (#{response.code}): #{response.body}"
    end

    result       = JSON.parse(response.body)
    reply_text   = result.dig("content", 0, "text").to_s.strip

    history << { "role" => "assistant", "content" => reply_text }
    call&.update!(conversation_history: history)

    reply_text
  end

  FAREWELL_PATTERNS = [
    /\b(goodbye|bye|farewell)\b/,
    /\b(adi[oó]s|hasta luego|hasta pronto|no gracias)\b/,
    /再见|拜拜|不用了|好的谢谢|谢谢再见|没有了谢谢/
  ].freeze

  SHORT_END_PATTERNS = [
    /\bno\b/,
    /\b(nada|listo|todo bien)\b/,
    /\b(done|finished|nothing)\b/
  ].freeze

  def self.wants_to_end?(speech)
    text = speech.downcase.strip
    return true if FAREWELL_PATTERNS.any? { |p| text.match?(p) }
    return true if SHORT_END_PATTERNS.any? { |p| text.match?(p) } && text.split.length <= 4

    false
  end

  # Generates a plain-English summary of the full call and saves it to call.ai_summary.
  def self.generate_summary(procedure:, call:)
    return if call.ai_summary.present?

    patient    = procedure.patient
    proc_name  = procedure.procedure_name&.downcase || "recent procedure"
    date_str   = procedure.procedure_date&.strftime("%-d %B") || "recently"
    pain       = call.pain_score.present? ? "#{call.pain_score}/10" : "not reported"
    swell      = call.swelling.nil?  ? "not reported" : (call.swelling  ? "yes" : "no")
    bleed      = call.bleeding.nil?  ? "not reported" : (call.bleeding  ? "yes" : "no")
    meds       = call.medication_compliant.nil? ? "not reported" : (call.medication_compliant ? "yes" : "no")
    escalated  = call.escalation_triggered? ? "YES — #{call.escalation_reason}" : "no"

    conversation_text = (call.conversation_history || []).map do |m|
      role = m["role"] == "user" ? "Patient" : "Maria"
      "#{role}: #{m["content"]}"
    end.join("\n")

    prompt = <<~PROMPT
      Summarise this post-procedure follow-up call for #{patient.first_name} #{patient.last_name} (#{proc_name}, #{date_str}).

      Clinical check-in results:
      - Pain: #{pain}
      - Swelling: #{swell}
      - Bleeding: #{bleed}
      - Taking medication: #{meds}
      - Escalated: #{escalated}

      Free conversation with patient:
      #{conversation_text.presence || "(no conversation)"}

      Write a concise clinical summary a dentist can read at a glance. Structure it as:
      1. One sentence on the clinical check-in results (pain, swelling, bleeding, medication).
      2. One sentence on any concerns the patient raised in the open question.
      3. If there was a conversation, one sentence summarising what the patient asked and what they were told.
      4. A final sentence on whether follow-up is needed and why.
    PROMPT

    uri     = URI(API_URL)
    request = Net::HTTP::Post.new(uri)
    request["x-api-key"]         = ENV.fetch("ANTHROPIC_API_KEY")
    request["anthropic-version"] = "2023-06-01"
    request["content-type"]      = "application/json"
    request.body = JSON.generate({
      model: MODEL,
      max_tokens: 300,
      messages: [{ "role" => "user", "content" => prompt }]
    })

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) { |http| http.request(request) }

    return unless response.is_a?(Net::HTTPSuccess)

    summary = JSON.parse(response.body).dig("content", 0, "text").to_s.strip
    call.update!(ai_summary: summary)
  rescue => e
    Rails.logger.error "[ClaudeService#generate_summary] #{e.message}"
  end

  private_class_method def self.bool_field(value)
    return "not reported" if value.nil?

    value ? "yes" : "no"
  end

  private_class_method def self.system_prompt(procedure, call)
    patient       = procedure.patient
    practice_name = procedure.practice.display_name
    clinic_phone  = CallScript.speak_phone(procedure.practice.phone_number)
    proc_name     = procedure.procedure_name&.downcase || "recent procedure"
    date_str      = procedure.procedure_date&.strftime("%-d %B") || "recently"

    pain  = call&.pain_score.present? ? "#{call.pain_score}/10" : "not reported"
    swell = bool_field(call&.swelling)
    bleed = bool_field(call&.bleeding)
    meds  = bool_field(call&.medication_compliant)

    language_instruction = case procedure.language
                           when "zh" then "You must respond entirely in Mandarin Chinese (简体中文)."
                           when "es" then "You must respond entirely in Spanish."
                           else           "You must respond entirely in English."
                           end

    <<~PROMPT
      You are Maria, a friendly virtual care assistant calling on behalf of #{practice_name}.
      #{language_instruction}
      You just completed a post-procedure check-in call with #{patient.first_name} #{patient.last_name}
      regarding their #{proc_name} on #{date_str}.

      Their check-in results:
      - Pain score: #{pain}
      - Swelling: #{swell}
      - Bleeding: #{bleed}
      - Taking medication as directed: #{meds}

      You are now in a free conversation where the patient can ask questions about their recovery.

      Rules:
      - Keep every response under 3 sentences. This is a phone call — be concise.
      - Be warm, clear, and reassuring.
      - Only give general recovery guidance consistent with research available about the specific procedure.
      - If the patient asks something clinical that requires a professional opinion, say: "That's a great question for the clinic team — you can reach them on #{clinic_phone}."
      - Never diagnose or prescribe.
      - Do not repeat yourself.
      - When the patient signals they are done, say a warm goodbye and mention the clinic number one last time.
    PROMPT
  end
end
