class InitiateCallJob < ApplicationJob
  def perform(completed_procedure_id)
    completed_procedure = CompletedProcedure.find(completed_procedure_id)
    practice            = completed_procedure.practice

    # unless within_call_window?(practice)
    #   Rails.logger.warn "InitiateCallJob: skipping call for procedure #{completed_procedure_id} — outside call window"
    #   return
    # end

    base_url   = ENV.fetch("APP_BASE_URL")
    twiml_url  = "#{base_url}/twilio/twiml?procedure_id=#{completed_procedure.id}"
    status_url = "#{base_url}/twilio/status?procedure_id=#{completed_procedure.id}"
    puts "part 1", twiml_url
    client     = Twilio::REST::Client.new(ENV.fetch("TWILIO_ACCOUNT_SID"), ENV.fetch("TWILIO_AUTH_TOKEN"))

    twilio_call = client.calls.create(
      from:                   ENV.fetch("TWILIO_PHONE_NUMBER"),
      to:                     completed_procedure.patient_phone_number,
      url:                    twiml_url,
      status_callback:        status_url,
      status_callback_method: "POST",
      status_callback_event:  %w[completed no-answer busy failed]
    )

    cwo = completed_procedure.call_with_outcomes.order(created_at: :desc).first ||
          completed_procedure.call_with_outcomes.create!(
            status:         :call_scheduled,
            language:       completed_procedure.language,
            attempt_number: 1
          )

    cwo.update!(retell_call_id: twilio_call.sid, started_at: Time.current)
  end

  private

  def within_call_window?(practice)
    return true unless practice.timezone.present? &&
                       practice.call_window_start.present? &&
                       practice.call_window_end.present?

    now       = Time.use_zone(practice.timezone) { Time.zone.now }
    now_mins = (now.hour * 60) + now.min
    start_mins = (practice.call_window_start.hour * 60) + practice.call_window_start.min
    end_mins   = (practice.call_window_end.hour * 60) + practice.call_window_end.min

    now_mins.between?(start_mins, end_mins)
  end
end
