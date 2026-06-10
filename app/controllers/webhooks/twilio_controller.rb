module Webhooks
  class TwilioController < ApplicationController
    include TwilioHelpers

    # POST /twilio/twiml?procedure_id=:id
    def twiml
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/confirmed?procedure_id=#{procedure.id}" method="POST" timeout="3" speechTimeout="2">
            #{say_open(procedure.language)}#{xml_escape(build_greeting(procedure))}</Say>
          </Gather>
          <Redirect method="POST">#{base}/twilio/confirmed?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/confirmed — patient says "yes" to identity
    def confirmed
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      speech   = params[:SpeechResult].to_s.downcase.strip
      declined = CallScript.declined_identity?(speech, procedure.language)

      if declined
        decline = xml_escape(CallScript.decline_for(language: procedure.language))
        return render xml: <<~XML, status: :ok
          <?xml version="1.0" encoding="UTF-8"?>
          <Response>
            #{say_open(procedure.language)}#{decline}</Say>
            <Hangup/>
          </Response>
        XML
      end

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(procedure.language)}#{xml_escape(build_reminders(procedure))}</Say>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/instructions_ack?procedure_id=#{procedure.id}" method="POST" timeout="5" speechTimeout="3">
          </Gather>
          <Redirect method="POST">#{base}/twilio/instructions_ack?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/instructions_ack — logs instructions_understood, speaks Q1, redirects to gather
    def instructions_ack
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      latest_call(procedure)&.update!(instructions_understood: true)

      question = xml_escape(CallScript.question(:pain, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(procedure.language)}#{question}</Say>
          <Redirect method="POST">#{base}/twilio/pain_gather?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/pain_gather — silent gather AFTER pain question TTS has finished
    def pain_gather
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/pain_score?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="2">
          </Gather>
          <Redirect method="POST">#{base}/twilio/pain_score?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/pain_score — Q1: logs pain_score, escalates if >= 7, asks Q2
    def pain_score
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      score = extract_pain_score(params[:SpeechResult].to_s)
      call  = latest_call(procedure)

      if call && score
        attrs = { pain_score: score }
        escalate!(attrs, call, "High pain score (#{score}/10)") if score >= 7
        call.update!(attrs)
      end

      question = xml_escape(CallScript.question(:swelling, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(procedure.language)}#{question}</Say>
          <Redirect method="POST">#{base}/twilio/swelling_gather?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    def swelling_gather
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/swelling?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="2">
          </Gather>
          <Redirect method="POST">#{base}/twilio/swelling?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/swelling — Q2: logs swelling, escalates if swelling + pain >= 7, asks Q3
    def swelling
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      has_swelling = CallScript.affirmative?(params[:SpeechResult].to_s, procedure.language)
      call = latest_call(procedure)

      if call
        attrs = { swelling: has_swelling }
        if has_swelling && call.pain_score.to_i >= 7
          escalate!(attrs, call, "Swelling with high pain score (#{call.pain_score}/10)")
        end
        call.update!(attrs)
      end

      question = xml_escape(CallScript.question(:bleeding, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(procedure.language)}#{question}</Say>
          <Redirect method="POST">#{base}/twilio/bleeding_gather?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    def bleeding_gather
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/bleeding?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="2">
          </Gather>
          <Redirect method="POST">#{base}/twilio/bleeding?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/bleeding — Q3: logs bleeding, immediate escalation if true, asks Q4
    def bleeding
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      has_bleeding = CallScript.affirmative?(params[:SpeechResult].to_s, procedure.language)
      call = latest_call(procedure)

      if call
        attrs = { bleeding: has_bleeding }
        escalate!(attrs, call, "Bleeding reported") if has_bleeding
        call.update!(attrs)
      end

      question = xml_escape(CallScript.question(:medication, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(procedure.language)}#{question}</Say>
          <Redirect method="POST">#{base}/twilio/medication_gather?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    def medication_gather
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/medication?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="2">
          </Gather>
          <Redirect method="POST">#{base}/twilio/medication?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/medication — Q4: logs medication_compliant (informational), asks Q5
    def medication
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      is_compliant = CallScript.affirmative?(params[:SpeechResult].to_s, procedure.language)
      latest_call(procedure)&.update!(medication_compliant: is_compliant)

      chat_prompt = xml_escape(CallScript.question(:chat_prompt, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(procedure.language)}#{chat_prompt}</Say>
          <Redirect method="POST">#{base}/twilio/chat_gather?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    def chat_gather
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/chat?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="2">
          </Gather>
          <Redirect method="POST">#{base}/twilio/chat?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/open_response — Q5: detects concern, sets final status, hands off to chat
    def open_response
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      speech = params[:SpeechResult].to_s
      call   = latest_call(procedure)

      if call
        is_concerning = CallScript.concerning_open_response?(speech, procedure.language)

        if is_concerning
          attrs = { open_concern_response: speech }
          escalate!(attrs, call, "Patient reported concerns")
          call.update!(attrs)
        else
          call.update!(
            open_concern_response: speech.presence,
            status: call.status == "escalated" ? call.status : :patient_fine
          )
        end
      end

      chat_prompt = xml_escape(CallScript.question(:chat_prompt, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/chat?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="3">
            #{say_open(procedure.language)}#{chat_prompt}</Say>
          </Gather>
          <Redirect method="POST">#{base}/twilio/chat?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/chat — LLM conversation loop
    def chat
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      speech = params[:SpeechResult].to_s
      call   = latest_call(procedure)
      phone  = procedure.practice.phone_number

      if speech.blank? || ClaudeService.wants_to_end?(speech)
        GenerateSummaryJob.perform_later(call.id) if call
        closing = xml_escape(CallScript.closing_for(phone: phone, language: procedure.language))
        return render xml: <<~XML, status: :ok
          <?xml version="1.0" encoding="UTF-8"?>
          <Response>
            #{say_open(procedure.language)}#{closing}</Say>
            <Hangup/>
          </Response>
        XML
      end

      max_turns = 6
      turn_count = (call&.conversation_history || []).count { |m| m["role"] == "assistant" }

      if turn_count >= max_turns
        GenerateSummaryJob.perform_later(call.id) if call
        closing = xml_escape(CallScript.closing_for(phone: phone, language: procedure.language))
        return render xml: <<~XML, status: :ok
          <?xml version="1.0" encoding="UTF-8"?>
          <Response>
            #{say_open(procedure.language)}#{closing}</Say>
            <Hangup/>
          </Response>
        XML
      end

      reply = ClaudeService.chat(procedure: procedure, call: call, patient_message: speech)

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/chat?procedure_id=#{procedure.id}" method="POST" timeout="3" speechTimeout="2">
            #{say_open(procedure.language)}#{xml_escape(reply)}</Say>
          </Gather>
          <Hangup/>
        </Response>
      XML
    rescue => e
      Rails.logger.error "[TwilioController#chat] #{e.class}: #{e.message}\n#{e.backtrace.first(5).join("\n")}"
      safe_phone = defined?(phone) ? phone : procedure&.practice&.phone_number
      lang = procedure&.language
      error_msg = case lang
                  when "es" then "Lo siento, tuve un problema técnico. Por favor llámenos al #{xml_escape(CallScript.speak_phone(safe_phone))} si tiene alguna pregunta. Adiós."
                  when "zh" then "非常抱歉，出现了技术问题。如有疑问，请拨打 #{xml_escape(CallScript.speak_phone(safe_phone))} 联系我们。再见。"
                  else           "I am sorry, I had a technical issue. Please call us on #{xml_escape(CallScript.speak_phone(safe_phone))} for any questions. Goodbye."
                  end
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(lang)}#{error_msg}</Say>
          <Hangup/>
        </Response>
      XML
    end

    # POST /twilio/status — Twilio call lifecycle events
    def status
      call = CallWithOutcome.find_by(retell_call_id: params[:CallSid])

      if call
        mapped = case params[:CallStatus]
                 when "busy", "failed", "no-answer", "canceled" then :no_answer
                 when "completed" then :no_answer if call.call_scheduled?
                 end
        call.update!(status: mapped) if mapped

        if params[:CallStatus] == "completed" && call.ai_summary.blank?
          procedure = call.completed_procedure
          ClaudeService.generate_summary(procedure: procedure, call: call)
        end
      end

      head :ok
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

    def render_not_found
      render xml: '<Response><Say voice="Polly.Olivia-Generative">We could not locate your record. Goodbye.</Say><Hangup/></Response>', status: :ok
    end

    def xml_escape(str)
      CGI.escapeHTML(str.to_s)
    end

    def build_greeting(procedure)
      CallScript.greeting_for(
        patient_name:  procedure.patient.first_name,
        practice_name: procedure.practice.display_name,
        language:      procedure.language
      )
    end

    def build_reminders(procedure)
      proc_name = procedure.procedure_name&.downcase || "recent procedure"
      date_str  = procedure.procedure_date&.strftime("%-d %B") || "recently"
      intro     = CallScript.call_intro_for(proc_name: proc_name, date_str: date_str, language: procedure.language)
      script    = CallScript.reminders_for(procedure.procedure_code, language: procedure.language)
      "#{intro} #{script}"
    end
  end
end
