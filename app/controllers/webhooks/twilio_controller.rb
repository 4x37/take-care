module Webhooks
  class TwilioController < ApplicationController
    skip_before_action :authenticate_user!
    skip_before_action :verify_authenticity_token

    PAIN_WORDS = {
      "zero" => 0, "one" => 1, "two" => 2, "three" => 3, "four" => 4,
      "five" => 5, "six" => 6, "seven" => 7, "eight" => 8, "nine" => 9, "ten" => 10
    }.freeze

    # POST /twilio/twiml?procedure_id=:id
    def twiml
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech" action="#{base}/twilio/confirmed?procedure_id=#{procedure.id}" method="POST" timeout="5" speechTimeout="auto">
            <Play>#{base}/twilio/tts/#{procedure.id}</Play>
          </Gather>
          <Hangup/>
        </Response>
      XML
    end

    # GET /twilio/tts/:id — greeting audio
    def tts
      procedure = CompletedProcedure.find_by(id: params[:id])
      return head :not_found unless procedure

      send_data DeepgramService.text_to_speech(build_greeting(procedure)),
                type: "audio/mpeg", disposition: "inline"
    rescue => e
      Rails.logger.error "[TwilioController#tts] #{e.message}"
      head :internal_server_error
    end

    # POST /twilio/confirmed — patient says "yes" to identity
    def confirmed
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      unless params[:SpeechResult].to_s.downcase.include?("yes")
        return render xml: <<~XML, status: :ok
          <?xml version="1.0" encoding="UTF-8"?>
          <Response>
            <Say><prosody rate="fast">I am sorry to have disturbed you. We will try again another time. Goodbye.</prosody></Say>
            <Hangup/>
          </Response>
        XML
      end

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech" action="#{base}/twilio/instructions_ack?procedure_id=#{procedure.id}" method="POST" timeout="10" speechTimeout="auto">
            <Play>#{base}/twilio/reminder_tts/#{procedure.id}</Play>
          </Gather>
          <Hangup/>
        </Response>
      XML
    end

    # GET /twilio/reminder_tts/:id — reminders audio
    def reminder_tts
      procedure = CompletedProcedure.find_by(id: params[:id])
      return head :not_found unless procedure

      send_data DeepgramService.text_to_speech(build_reminders(procedure)),
                type: "audio/mpeg", disposition: "inline"
    rescue => e
      Rails.logger.error "[TwilioController#reminder_tts] #{e.message}"
      head :internal_server_error
    end

    # POST /twilio/instructions_ack — logs instructions_understood, asks Q1
    def instructions_ack
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      understood = params[:SpeechResult].to_s.downcase.include?("yes")
      latest_call(procedure)&.update!(instructions_understood: understood)

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech" action="#{base}/twilio/pain_score?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            <Say><prosody rate="fast">On a scale of 0 to 10, how would you rate your pain right now, where 0 is no pain and 10 is the worst pain you can imagine?</prosody></Say>
          </Gather>
          <Hangup/>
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

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech" action="#{base}/twilio/swelling?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            <Say><prosody rate="fast">Is there any swelling, yes or no?</prosody></Say>
          </Gather>
          <Hangup/>
        </Response>
      XML
    end

    # POST /twilio/swelling — Q2: logs swelling, escalates if swelling + pain >= 7, asks Q3
    def swelling
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      has_swelling = params[:SpeechResult].to_s.downcase.include?("yes")
      call = latest_call(procedure)

      if call
        attrs = { swelling: has_swelling }
        if has_swelling && call.pain_score.to_i >= 7
          escalate!(attrs, call, "Swelling with high pain score (#{call.pain_score}/10)")
        end
        call.update!(attrs)
      end

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech" action="#{base}/twilio/bleeding?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            <Say><prosody rate="fast">Is there any bleeding from the area, yes or no?</prosody></Say>
          </Gather>
          <Hangup/>
        </Response>
      XML
    end

    # POST /twilio/bleeding — Q3: logs bleeding, immediate escalation if true, asks Q4
    def bleeding
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      has_bleeding = params[:SpeechResult].to_s.downcase.include?("yes")
      call = latest_call(procedure)

      if call
        attrs = { bleeding: has_bleeding }
        escalate!(attrs, call, "Bleeding reported") if has_bleeding
        call.update!(attrs)
      end

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech" action="#{base}/twilio/medication?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            <Say><prosody rate="fast">Are you taking your medication as directed, yes or no?</prosody></Say>
          </Gather>
          <Hangup/>
        </Response>
      XML
    end

    # POST /twilio/medication — Q4: logs medication_compliant (informational), asks Q5
    def medication
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      is_compliant = params[:SpeechResult].to_s.downcase.include?("yes")
      latest_call(procedure)&.update!(medication_compliant: is_compliant)

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech" action="#{base}/twilio/open_response?procedure_id=#{procedure.id}" method="POST" timeout="10" speechTimeout="auto">
            <Say><prosody rate="fast">Is there anything else about your recovery that is worrying you?</prosody></Say>
          </Gather>
          <Hangup/>
        </Response>
      XML
    end

    # POST /twilio/open_response — Q5: detects concern, sets final status, ends call
    def open_response
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      speech = params[:SpeechResult].to_s
      call   = latest_call(procedure)

      if call
        no_words = %w[no nothing none nope fine okay good well]
        is_concerning = speech.strip.present? && no_words.none? { |w| speech.downcase.include?(w) }

        if is_concerning
          attrs = {}
          escalate!(attrs, call, "Patient reported concerns")
          call.update!(attrs)
        elsif call.status != "escalated"
          call.update!(status: :patient_fine)
        end
      end

      phone = procedure.practice.phone_number

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Say><prosody rate="fast">Thanks for the response. Our clinic phone number is #{phone} for any urgent enquiries. Goodbye.</prosody></Say>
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
      render xml: "<Response><Say>We could not locate your record. Goodbye.</Say><Hangup/></Response>", status: :ok
    end

    def build_greeting(procedure)
      patient       = procedure.patient
      practice_name = procedure.practice.display_name
      "Hello, I am Maria, a virtual care assistant from #{practice_name}. Am I speaking with #{patient.first_name}?"
    end

    def build_reminders(procedure)
      proc_name = procedure.procedure_name&.downcase || "recent procedure"
      date_str  = procedure.procedure_date&.strftime("%-d %B") || "recently"
      "I am calling regarding your #{proc_name} on #{date_str}. " \
      "Before I check in with you, a few quick reminders from the practice. " \
      "Avoid rinsing, spitting, or using a straw for the first 24 hours. " \
      "Do not smoke or vape for at least three days. " \
      "Take your pain relief as prescribed, take it regularly, do not wait until the pain is severe. " \
      "Apply an ice pack to the outside of your face, 20 minutes on, 20 minutes off, for the first 24 hours. " \
      "Avoid strenuous exercise for at least 48 hours. " \
      "Eat soft foods only and avoid hard, crunchy, or very hot food and drinks. " \
      "Take your antibiotics exactly as prescribed and finish the full course. " \
      "Does all of that make sense?"
    end

    def extract_pain_score(speech)
      if (m = speech.match(/\b(\d{1,2})\b/))
        n = m[1].to_i
        return n if n.between?(0, 10)
      end
      PAIN_WORDS.each { |word, num| return num if speech.downcase.include?(word) }
      nil
    end
  end
end
