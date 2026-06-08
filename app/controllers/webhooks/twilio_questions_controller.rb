module Webhooks
  class TwilioQuestionsController < ApplicationController
    include TwilioHelpers

    PAIN_WORDS = {
      "zero" => 0, "one" => 1, "two" => 2, "three" => 3, "four" => 4,
      "five" => 5, "six" => 6, "seven" => 7, "eight" => 8, "nine" => 9, "ten" => 10,
      "零" => 0, "一" => 1, "二" => 2, "三" => 3, "四" => 4,
      "五" => 5, "六" => 6, "七" => 7, "八" => 8, "九" => 9, "十" => 10
    }.freeze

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

      question = CGI.escapeHTML(CallScript.question(:swelling, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/swelling?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            #{say_open(procedure.language)}<prosody rate="fast">#{question}</prosody></Say>
          </Gather>
          <Hangup/>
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
        escalate!(attrs, call, "Swelling with high pain score (#{call.pain_score}/10)") if has_swelling && call.pain_score.to_i >= 7
        call.update!(attrs)
      end

      question = CGI.escapeHTML(CallScript.question(:bleeding, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/bleeding?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            #{say_open(procedure.language)}<prosody rate="fast">#{question}</prosody></Say>
          </Gather>
          <Hangup/>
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

      question = CGI.escapeHTML(CallScript.question(:medication, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/medication?procedure_id=#{procedure.id}" method="POST" timeout="8" speechTimeout="auto">
            #{say_open(procedure.language)}<prosody rate="fast">#{question}</prosody></Say>
          </Gather>
          <Hangup/>
        </Response>
      XML
    end

    # POST /twilio/medication — Q4: logs medication_compliant, asks Q5
    def medication
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])
      return render_not_found unless procedure

      is_compliant = CallScript.affirmative?(params[:SpeechResult].to_s, procedure.language)
      latest_call(procedure)&.update!(medication_compliant: is_compliant)

      question = CGI.escapeHTML(CallScript.question(:open, procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Gather input="speech"#{gather_lang(procedure.language)} action="#{base}/twilio/open_response?procedure_id=#{procedure.id}" method="POST" timeout="10" speechTimeout="auto">
            #{say_open(procedure.language)}<prosody rate="fast">#{question}</prosody></Say>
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
        is_concerning = CallScript.concerning_open_response?(speech, procedure.language)

        if is_concerning
          attrs = {}
          escalate!(attrs, call, "Patient reported concerns")
          call.update!(attrs)
        elsif call.status != "escalated"
          call.update!(status: :patient_fine)
        end
      end

      closing = CGI.escapeHTML(CallScript.closing_for(phone: procedure.practice.phone_number, language: procedure.language))
      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          #{say_open(procedure.language)}<prosody rate="fast">#{closing}</prosody></Say>
          <Hangup/>
        </Response>
      XML
    end

    private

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
