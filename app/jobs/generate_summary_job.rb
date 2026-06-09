class GenerateSummaryJob < ApplicationJob
  queue_as :default

  def perform(call_id)
    call      = CallWithOutcome.find(call_id)
    procedure = call.completed_procedure
    ClaudeService.generate_summary(procedure: procedure, call: call)
  end
end
