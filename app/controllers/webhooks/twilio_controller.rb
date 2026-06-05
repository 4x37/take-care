module Webhooks
  class TwilioController < ApplicationController
    skip_before_action :authenticate_user!
    skip_before_action :verify_authenticity_token

    # ── 1. Patient picks up ─────────────────────────────────────────────────
    #
    # POST /twilio/twiml?procedure_id=:id
    # Twilio fetches this the moment the patient answers.
    # We respond with TwiML: play Deepgram TTS greeting, then record the response.
    def twiml
      procedure = CompletedProcedure.find_by(id: params[:procedure_id])

      unless procedure
        render xml: "<Response><Say>We could not locate your record. Goodbye.</Say><Hangup/></Response>", status: :ok
        return
      end

      tts_url      = "#{request.base_url}/twilio/tts/#{procedure.id}"
      callback_url = "#{request.base_url}/twilio/recording"

      render xml: <<~XML, status: :ok
        <?xml version="1.0" encoding="UTF-8"?>
        <Response>
          <Play>#{tts_url}</Play>
          <Record
            action="#{callback_url}"
            maxLength="60"
            timeout="5"
            playBeep="true"
            trim="trim-silence"
          />
        </Response>
      XML
    end

    # ── 2. Serve Deepgram TTS audio ─────────────────────────────────────────
    #
    # GET /twilio/tts/:id
    # Twilio GETs this to fetch the greeting audio.
    # We call Deepgram TTS and stream the MP3 bytes back directly.
    def tts
      procedure = CompletedProcedure.find_by(id: params[:id])

      unless procedure
        head :not_found
        return
      end

      audio_bytes = DeepgramService.text_to_speech(build_greeting(procedure))
      send_data audio_bytes, type: "audio/mpeg", disposition: "inline"
    rescue => e
      Rails.logger.error "[Webhooks::TwilioController#tts] #{e.message}"
      head :internal_server_error
    end

    # ── 3. Patient finished speaking ────────────────────────────────────────
    #
    # POST /twilio/recording
    # Twilio POSTs here when the <Record> ends.
    # Params include: CallSid, RecordingUrl, RecordingDuration
    def recording
      call = CallWithOutcome.find_by(retell_call_id: params[:CallSid])

      if call.nil?
        Rails.logger.warn "[Webhooks::TwilioController#recording] No CallWithOutcome for CallSid #{params[:CallSid]}"
        render xml: "<Response><Hangup/></Response>", status: :ok
        return
      end

      call.update!(
        recording_url:    "#{params[:RecordingUrl]}.mp3",
        duration_seconds: params[:RecordingDuration].to_i
      )

      # Wait 10 seconds before transcribing — gives Twilio time to finish
      # processing the recording file before we try to download it.
      TranscribeRecordingJob.set(wait: 10.seconds).perform_later(call.id)

      render xml: "<Response><Hangup/></Response>", status: :ok
    end

    # ── 4. Call status changed ──────────────────────────────────────────────
    #
    # POST /twilio/status
    # Twilio fires this at every call stage — we use it to catch failures.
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
      patient   = procedure.patient
      proc_name = procedure.procedure_name&.downcase || "recent procedure"
      date_str  = procedure.procedure_date&.strftime("%-d %B") || "recently"

      <<~TEXT.squish
        Hello #{patient.first_name}. This is an automated follow-up call from your dental clinic
        regarding your #{proc_name} on #{date_str}.
        How are you feeling? Please leave your response after the beep.
      TEXT
    end
  end
end
