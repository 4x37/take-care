class TranscribeRecordingJob < ApplicationJob
  queue_as :default

  def perform(call_with_outcome_id)
    call      = CallWithOutcome.find(call_with_outcome_id)
    procedure = call.completed_procedure
    patient   = procedure.patient

    Rails.logger.info "[TranscribeRecordingJob] Transcribing call #{call.retell_call_id}"

    transcript = DeepgramService.transcribe_recording(call.recording_url)

    Rails.logger.info "[TranscribeRecordingJob] Transcript: #{transcript.inspect}"

    problem_reported, problem_description = analyze_response(transcript)
    summary = build_summary(patient, procedure, transcript, problem_reported)

    call.update!(
      ai_summary:           summary,
      escalation_triggered: problem_reported,
      escalation_reason:    problem_description,
      status:               problem_reported ? :escalated : :patient_fine
    )

    Rails.logger.info "[TranscribeRecordingJob] Done. Problem reported: #{problem_reported}"
  rescue => e
    Rails.logger.error "[TranscribeRecordingJob] Error: #{e.message}"
    CallWithOutcome.find(call_with_outcome_id).update!(status: :no_answer)
    raise
  end

  private

  # Scan the transcript for signals that the patient has a problem.
  # Returns [problem_reported (Boolean), problem_description (String or nil)]
  def analyze_response(transcript)
    return [false, nil] if transcript.blank?

    text = transcript.downcase

    problem_keywords = %w[
      no not pain hurt hurts hurting ache aching sore
      swelling swollen bleeding bleed worse bad problem
      issue concern uncomfortable difficult trouble worried
    ]

    okay_keywords = %w[yes yeah yep fine good great okay ok wonderful perfect]

    has_problem     = problem_keywords.any? { |w| text.include?(w) }
    is_clearly_okay = okay_keywords.any? { |w| text.split(/\W+/).include?(w) }

    if has_problem && !is_clearly_okay
      [true, transcript]
    else
      [false, nil]
    end
  end

  def build_summary(patient, procedure, transcript, problem_reported)
    proc_name = procedure.procedure_name&.downcase || "recent procedure"

    if problem_reported
      "#{patient.first_name} may have a problem after their #{proc_name}. " \
        "They said: \"#{transcript}\""
    else
      "#{patient.first_name} is doing well after their #{proc_name}. No issues reported."
    end
  end
end
