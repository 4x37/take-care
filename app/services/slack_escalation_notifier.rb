require "net/http"

class SlackEscalationNotifier
  def self.call(call_with_outcome)

  # client = Slack::Web::Client.new
  # client.chat_postMessage(channel: '#general', text: 'Hello World', as_user: true)

    webhook_url = ENV["SLACK_ESCALATION_WEBHOOK_URL"]
    return unless webhook_url.present?

    patient = call_with_outcome.completed_procedure.patient
    patient_name = "#{patient.first_name} #{patient.last_name}"
    call_date = call_with_outcome.started_at&.strftime("%-d %B %Y at %-I:%M %p") || "Unknown"
    summary = call_with_outcome.ai_summary.presence || "No summary available"

    payload = {
      blocks: [
        {
          type: "header",
          text: { type: "plain_text", text: "Escalated Patient Call" }
        },
        {
          type: "section",
          fields: [
            { type: "mrkdwn", text: "*Patient:*\n#{patient_name}" },
            { type: "mrkdwn", text: "*Call Date:*\n#{call_date}" }
          ]
        },
        {
          type: "section",
          text: { type: "mrkdwn", text: "*AI Summary:*\n#{summary}" }
        }
      ]
    }

    uri = URI.parse(webhook_url)
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    request = Net::HTTP::Post.new(uri.request_uri, "Content-Type" => "application/json")
    request.body = payload.to_json
    http.request(request)
  rescue => e
    Rails.logger.error "SlackEscalationNotifier failed: #{e.message}"
  end
end
