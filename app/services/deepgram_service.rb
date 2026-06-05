require "net/http"
require "uri"
require "json"

class DeepgramService
  API_BASE = "https://api.deepgram.com/v1"

  # Convert text to MP3 audio bytes.
  # Returns raw MP3 bytes on success, raises on failure.
  #
  # voice: any Deepgram Aura model — see https://developers.deepgram.com/docs/tts-models
  def self.text_to_speech(text, voice: "aura-2-luna-en", speed: 1.2)
    uri = URI("#{API_BASE}/speak?model=#{voice}&speed=#{speed}")

    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Token #{api_key}"
    request["Content-Type"]  = "application/json"
    request["Accept"]        = "audio/mpeg"
    request.body = JSON.generate({ text: text })

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    unless response.is_a?(Net::HTTPSuccess)
      raise "Deepgram TTS failed (#{response.code}): #{response.body}"
    end

    response.body
  end

  # Transcribe a Twilio recording and return the transcript as a string.
  # recording_url: the RecordingUrl param Twilio sends to our webhook
  def self.transcribe_recording(recording_url)
    audio_bytes = download_twilio_recording(recording_url)

    uri = URI("#{API_BASE}/listen?model=nova-3&smart_format=true&punctuate=true")

    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Token #{api_key}"
    request["Content-Type"]  = "audio/mpeg"
    request.body = audio_bytes

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    unless response.is_a?(Net::HTTPSuccess)
      raise "Deepgram STT failed (#{response.code}): #{response.body}"
    end

    result = JSON.parse(response.body)
    result.dig("results", "channels", 0, "alternatives", 0, "transcript") || ""
  end

  def self.download_twilio_recording(url)
    uri = URI("#{url}")

    request = Net::HTTP::Get.new(uri)
    request.basic_auth(
      ENV.fetch("TWILIO_ACCOUNT_SID"),
      ENV.fetch("TWILIO_AUTH_TOKEN")
    )

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
      http.request(request)
    end

    # Twilio sometimes redirects to a CDN — follow it
    if response.is_a?(Net::HTTPRedirection)
      uri      = URI(response["location"])
      request  = Net::HTTP::Get.new(uri)
      response = Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
        http.request(request)
      end
    end

    unless response.is_a?(Net::HTTPSuccess)
      raise "Failed to download Twilio recording (#{response.code})"
    end

    response.body
  end

  def self.api_key
    ENV.fetch("DEEPGRAM_API_KEY")
  end

  private_class_method :download_twilio_recording, :api_key
end
