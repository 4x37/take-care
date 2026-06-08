module Webhooks
  class TwilioController < ApplicationController
    include TwilioHelpers

    # POST /twilio/twiml?procedure_id=:id
    def twiml
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      greeting = CGI.escapeHTML(build_greeting(procedure))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/confirmed?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            #{say_open(procedure.language)}<prosody rate="fast">#{greeting}</prosody></Say>
          </Gather>
          <Redirect method="POST">#{base}/twilio/confirmed?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/confirmed — patient confirms identity
    def confirmed
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      speech   = params[:SpeechResult].to_s.downcase.strip
      declined = CallScript.declined_identity?(speech, procedure.language)

      if declined
        decline = CGI.escapeHTML(CallScript.decline_for(language: procedure.language))
        return render xml: <<~XML, status: :ok
          <?xml version="1.0" encoding="UTF-8"?>
          <Response>
            #{say_open(procedure.language)}<prosody rate="fast">#{decline}</prosody></Say>
            <Hangup/>
          </Response>
        XML
      end

      reminders = CGI.escapeHTML(build_reminders(procedure))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(procedure.language)}<prosody rate="fast">#{reminders}</prosody></Say>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/instructions_ack?procedure_id=#{procedure.id}" method="POST" timeout="6" speechTimeout="auto">
          </Gather>
          <Redirect method="POST">#{base}/twilio/instructions_ack?procedure_id=#{procedure.id}</Redirect>
        </Response>
      XML
    end

    # POST /twilio/instructions_ack — logs instructions_understood, asks Q1
    def instructions_ack
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      understood = CallScript.affirmative?(params[:SpeechResult].to_s, procedure.language)
      latest_call(procedure)&.update!(instructions_understood: understood)

      question = CGI.escapeHTML(CallScript.question(:pain, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/pain_score?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            #{say_open(procedure.language)}<prosody rate="fast">#{question}</prosody></Say>
          </Gather>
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
                 end
        call.update!(status: mapped) if mapped
      end

      head :ok
    end

    private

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
