# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Practice
practice = Practice.find_or_create_by!(name: "Smile & Dial Dental Clinic") do |p|
  p.display_name = "Smile & Dial"
  p.contact_email = "admin@example.com"
  p.phone_number = "+61412345678"
  p.region = "NSW"
  p.timezone = "Australia/Sydney"
  p.call_window_start = "09:00"
  p.call_window_end = "18:00"
  p.consent_confirmed = true
  p.ai_disclaimer_accepted = true
  p.terms_accepted_at = Time.current
end

puts "Practice: #{practice.display_name}"

# Admin / Staff Users
staff = [
  { email: "admin@example.com", password: "123123" },
  { email: "staff@example.com", password: "123123" }
]

staff.each do |attrs|
  user = User.find_or_create_by!(email: attrs[:email]) do |u|
    u.password = attrs[:password]
    u.password_confirmation = attrs[:password]
    u.practice = practice
  end
  user.update!(practice: practice) if user.practice.nil?
  puts "User: #{user.email}"
end

# Patients
patients = [
  { id: 1,  first_name: "Maria",    last_name: "Santos",    phone_number: "+61411000001", language: "en", opt_in: true,  date_of_birth: "1985-03-12", practice_id: practice.id },
  { id: 2,  first_name: "Wei",      last_name: "Zhang",     phone_number: "+61411000002", language: "zh", opt_in: true,  date_of_birth: "1990-07-24", practice_id: practice.id },
  { id: 3,  first_name: "Nguyen",   last_name: "Thi Lan",   phone_number: "+61411000003", language: "vi", opt_in: true,  date_of_birth: "1978-11-05", practice_id: practice.id },
  { id: 4,  first_name: "John",     last_name: "Smith",     phone_number: "+61411000004", language: "en", opt_in: false, date_of_birth: "1965-01-30", practice_id: practice.id },
  { id: 5,  first_name: "Amina",    last_name: "Hussain",   phone_number: "+61411000005", language: "ar", opt_in: true,  date_of_birth: "1992-06-18", practice_id: practice.id },
  { id: 6,  first_name: "Carlos",   last_name: "Rivera",    phone_number: "+61411000006", language: "es", opt_in: true,  date_of_birth: "1988-09-02", practice_id: practice.id },
  { id: 7,  first_name: "Priya",    last_name: "Patel",     phone_number: "+61411000007", language: "hi", opt_in: true,  date_of_birth: "1995-04-14", practice_id: practice.id },
  { id: 8,  first_name: "James",    last_name: "O'Brien",   phone_number: "+61411000008", language: "en", opt_in: false, date_of_birth: "1970-12-08", practice_id: practice.id },
  { id: 9,  first_name: "Fatima",   last_name: "Al-Farsi",  phone_number: "+61411000009", language: "ar", opt_in: true,  date_of_birth: "1983-08-27", practice_id: practice.id },
  { id: 10, first_name: "Yuki",     last_name: "Tanaka",    phone_number: "+61411000010", language: "ja", opt_in: true,  date_of_birth: "1997-02-19", practice_id: practice.id }
]

patients.each do |attrs|
  patient = Patient.find_or_create_by!(phone_number: attrs[:phone_number], practice_id: attrs[:practice_id]) do |p|
    p.first_name    = attrs[:first_name]
    p.last_name     = attrs[:last_name]
    p.language      = attrs[:language]
    p.opt_in        = attrs[:opt_in]
    p.date_of_birth = attrs[:date_of_birth]
  end
  patient.update!(date_of_birth: attrs[:date_of_birth]) if patient.date_of_birth.nil?
  puts "Patient: #{patient.first_name} #{patient.last_name}"
end

# Completed Procedures
completed_procedures_data = [
  # Maria Santos
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "415", procedure_name: "Root canal prep — one canal",              procedure_date: "2024-01-15" },
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "417", procedure_name: "Root canal obturation — one canal",        procedure_date: "2024-01-29" },
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2024-03-20" },
  # Wei Zhang
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2024-02-08" },
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "243", procedure_name: "Bone graft — per tooth or implant",        procedure_date: "2024-02-08" },
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "688", procedure_name: "Implant — single stage",                   procedure_date: "2024-04-12" },
  # Nguyen Thi Lan
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "322", procedure_name: "Impacted tooth removal",                   procedure_date: "2024-03-01" },
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "243", procedure_name: "Bone graft — per tooth or implant",        procedure_date: "2024-03-01" },
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "246", procedure_name: "Sinus lift — trans-alveolar",              procedure_date: "2024-05-19" },
  # John Smith
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "419", procedure_name: "Emergency pulp extirpation",               procedure_date: "2024-01-22" },
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "415", procedure_name: "Root canal prep — one canal",              procedure_date: "2024-02-14" },
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "417", procedure_name: "Root canal obturation — one canal",        procedure_date: "2024-03-05" },
  # Amina Hussain
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2024-04-03" },
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "684", procedure_name: "Implant — first stage two-stage",          procedure_date: "2024-06-11" },
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "247", procedure_name: "Sinus lift — lateral wall",                procedure_date: "2024-08-20" },
  # Carlos Rivera
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "314", procedure_name: "Surgical extraction",                      procedure_date: "2024-02-20" },
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "243", procedure_name: "Bone graft — per tooth or implant",        procedure_date: "2024-03-14" },
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "689", procedure_name: "Implant — second stage",                   procedure_date: "2024-07-22" },
  # Priya Patel
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "419", procedure_name: "Emergency pulp extirpation",               procedure_date: "2024-05-08" },
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "416", procedure_name: "Root canal prep — additional canal",       procedure_date: "2024-05-22" },
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "418", procedure_name: "Root canal obturation — additional canal", procedure_date: "2024-06-05" },
  # James O'Brien
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "323", procedure_name: "Impacted tooth removal",                   procedure_date: "2024-03-25" },
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "314", procedure_name: "Surgical extraction",                      procedure_date: "2024-04-18" },
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "242", procedure_name: "Periodontal surgery — 4+ teeth",           procedure_date: "2024-06-05" },
  # Fatima Al-Farsi
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "415", procedure_name: "Root canal prep — one canal",              procedure_date: "2024-01-10" },
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "431", procedure_name: "Periapical curettage",                     procedure_date: "2024-02-14" },
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "432", procedure_name: "Apicectomy",                               procedure_date: "2024-03-28" },
  # Yuki Tanaka
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2024-06-14" },
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "314", procedure_name: "Surgical extraction",                      procedure_date: "2024-07-10" },
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "244", procedure_name: "Bone graft — block",                       procedure_date: "2024-08-21" }
]

completed_procedures_data.each do |attrs|
  patient = Patient.find_by!(
    first_name:  attrs[:first_name],
    last_name:   attrs[:last_name],
    practice_id: practice.id
  )

  CompletedProcedure.find_or_create_by!(
    patient_id:     patient.id,
    procedure_code: attrs[:procedure_code],
    procedure_date: attrs[:procedure_date]
  ) do |cp|
    cp.procedure_name       = attrs[:procedure_name]
    cp.patient_phone_number = patient.phone_number
    cp.practice_id          = patient.practice_id
    cp.language             = patient.language
  end

  puts "CompletedProcedure: #{attrs[:procedure_name]} for #{patient.first_name} #{patient.last_name}"
end

ActiveRecord::Base.connection.reset_pk_sequence!("completed_procedures")

# Calls with Outcomes
calls_with_outcomes_data = [
  # Maria Santos
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "415", procedure_date: "2024-01-15",
    attempt_number: 1, status: "patient_fine", started_at: "2024-01-17 10:00:00", duration_seconds: 234, language: "en",
    pain_score: 4, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Patient reported mild pain following root canal prep. Medication compliance confirmed. No concerning symptoms.",
    retell_call_id: "call_001", recording_url: "https://recordings.example.com/call_001.mp3", transcript_url: "https://transcripts.example.com/call_001.txt" },
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "417", procedure_date: "2024-01-29",
    attempt_number: 1, status: "patient_fine", started_at: "2024-01-31 10:00:00", duration_seconds: 198, language: "en",
    pain_score: 3, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Patient recovering well after root canal obturation. Pain minimal and decreasing. No complications reported.",
    retell_call_id: "call_002", recording_url: "https://recordings.example.com/call_002.mp3", transcript_url: "https://transcripts.example.com/call_002.txt" },
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "311", procedure_date: "2024-03-20",
    attempt_number: 1, status: "patient_fine", started_at: "2024-03-22 14:00:00", duration_seconds: 175, language: "en",
    pain_score: 2, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Mild swelling noted at extraction site but within normal range. Patient managing well with prescribed pain relief.",
    retell_call_id: "call_003", recording_url: "https://recordings.example.com/call_003.mp3", transcript_url: "https://transcripts.example.com/call_003.txt" },
  # Wei Zhang
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "311", procedure_date: "2024-02-08",
    attempt_number: 1, status: "patient_fine", started_at: "2024-02-10 11:00:00", duration_seconds: 162, language: "zh",
    pain_score: 2, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Uneventful recovery following simple extraction. Patient comfortable and following post-op instructions.",
    retell_call_id: "call_004", recording_url: "https://recordings.example.com/call_004.mp3", transcript_url: "https://transcripts.example.com/call_004.txt" },
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "243", procedure_date: "2024-02-08",
    attempt_number: 1, status: "patient_fine", started_at: "2024-02-12 09:00:00", duration_seconds: 287, language: "zh",
    pain_score: 5, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Moderate swelling present after bone graft, consistent with expected healing. Patient taking medication as directed.",
    retell_call_id: "call_005", recording_url: "https://recordings.example.com/call_005.mp3", transcript_url: "https://transcripts.example.com/call_005.txt" },
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "688", procedure_date: "2024-04-12",
    attempt_number: 1, status: "patient_fine", started_at: "2024-04-14 10:00:00", duration_seconds: 261, language: "zh",
    pain_score: 4, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Post-implant swelling reported. Patient following soft diet instructions and maintaining oral hygiene as advised.",
    retell_call_id: "call_006", recording_url: "https://recordings.example.com/call_006.mp3", transcript_url: "https://transcripts.example.com/call_006.txt" },
  # Nguyen Thi Lan
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "322", procedure_date: "2024-03-01",
    attempt_number: 1, status: "patient_fine", started_at: "2024-03-03 15:00:00", duration_seconds: 312, language: "vi",
    pain_score: 6, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Significant swelling after impacted tooth removal, consistent with procedure complexity. Pain managed with prescribed medication.",
    retell_call_id: "call_007", recording_url: "https://recordings.example.com/call_007.mp3", transcript_url: "https://transcripts.example.com/call_007.txt" },
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "243", procedure_date: "2024-03-01",
    attempt_number: 1, status: "patient_fine", started_at: "2024-03-05 10:00:00", duration_seconds: 244, language: "vi",
    pain_score: 5, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Swelling and discomfort following bone graft within expected range. Patient compliant with post-operative care instructions.",
    retell_call_id: "call_008", recording_url: "https://recordings.example.com/call_008.mp3", transcript_url: "https://transcripts.example.com/call_008.txt" },
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "246", procedure_date: "2024-05-19",
    attempt_number: 1, status: "patient_fine", started_at: "2024-05-21 11:00:00", duration_seconds: 223, language: "vi",
    pain_score: 4, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Recovery progressing well after trans-alveolar sinus lift. No unexpected symptoms. Patient adhering to dietary restrictions.",
    retell_call_id: "call_009", recording_url: "https://recordings.example.com/call_009.mp3", transcript_url: "https://transcripts.example.com/call_009.txt" },
  # John Smith
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "419", procedure_date: "2024-01-22",
    attempt_number: 1, status: "escalated", started_at: "2024-01-24 09:00:00", duration_seconds: 389, language: "en",
    pain_score: 8, bleeding: false, swelling: false, medication_compliant: false, instructions_understood: true,
    escalation_triggered: true, escalation_reason: "Patient reporting severe unmanaged pain (score 8/10). Not taking prescribed medication as directed. Requires urgent practitioner review.",
    ai_summary: "High pain score reported. Patient has not been taking prescribed antibiotics consistently. Escalated for practitioner follow-up.",
    retell_call_id: "call_010", recording_url: "https://recordings.example.com/call_010.mp3", transcript_url: "https://transcripts.example.com/call_010.txt" },
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "415", procedure_date: "2024-02-14",
    attempt_number: 1, status: "patient_fine", started_at: "2024-02-16 10:00:00", duration_seconds: 256, language: "en",
    pain_score: 5, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Moderate pain following root canal prep, managing adequately with medication. Patient now compliant with prescribed course.",
    retell_call_id: "call_011", recording_url: "https://recordings.example.com/call_011.mp3", transcript_url: "https://transcripts.example.com/call_011.txt" },
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "417", procedure_date: "2024-03-05",
    attempt_number: 1, status: "patient_fine", started_at: "2024-03-07 10:00:00", duration_seconds: 189, language: "en",
    pain_score: 3, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Patient recovering well after root canal obturation. Pain significantly reduced compared to previous call.",
    retell_call_id: "call_012", recording_url: "https://recordings.example.com/call_012.mp3", transcript_url: "https://transcripts.example.com/call_012.txt" },
  # Amina Hussain
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "311", procedure_date: "2024-04-03",
    attempt_number: 1, status: "patient_fine", started_at: "2024-04-05 14:00:00", duration_seconds: 154, language: "ar",
    pain_score: 2, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Smooth recovery after simple extraction. Minimal discomfort reported and healing progressing as expected.",
    retell_call_id: "call_013", recording_url: "https://recordings.example.com/call_013.mp3", transcript_url: "https://transcripts.example.com/call_013.txt" },
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "684", procedure_date: "2024-06-11",
    attempt_number: 1, status: "patient_fine", started_at: "2024-06-13 10:00:00", duration_seconds: 275, language: "ar",
    pain_score: 5, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Expected swelling after first-stage implant placement. Patient following soft diet and hygiene instructions correctly.",
    retell_call_id: "call_014", recording_url: "https://recordings.example.com/call_014.mp3", transcript_url: "https://transcripts.example.com/call_014.txt" },
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "247", procedure_date: "2024-08-20",
    attempt_number: 1, status: "escalated", started_at: "2024-08-22 11:00:00", duration_seconds: 341, language: "ar",
    pain_score: 7, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: true, escalation_reason: "Pain score 7/10 with notable swelling two days after lateral wall sinus lift. Requires practitioner review to rule out complications.",
    ai_summary: "Elevated pain and swelling following lateral wall sinus lift. Escalated for clinical review as a precaution.",
    retell_call_id: "call_015", recording_url: "https://recordings.example.com/call_015.mp3", transcript_url: "https://transcripts.example.com/call_015.txt" },
  # Carlos Rivera
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "314", procedure_date: "2024-02-20",
    attempt_number: 1, status: "escalated", started_at: "2024-02-22 09:00:00", duration_seconds: 356, language: "es",
    pain_score: 5, bleeding: true, swelling: true, medication_compliant: false, instructions_understood: true,
    escalation_triggered: true, escalation_reason: "Active bleeding reported at extraction site. Patient not following post-op instructions regarding diet. Requires immediate practitioner contact.",
    ai_summary: "Bleeding and swelling present post-surgical extraction. Patient not adhering to dietary restrictions. Escalated for urgent review.",
    retell_call_id: "call_016", recording_url: "https://recordings.example.com/call_016.mp3", transcript_url: "https://transcripts.example.com/call_016.txt" },
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "243", procedure_date: "2024-03-14",
    attempt_number: 1, status: "patient_fine", started_at: "2024-03-16 10:00:00", duration_seconds: 241, language: "es",
    pain_score: 4, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Swelling at bone graft site is within normal post-operative range. Patient now compliant with medication and care instructions.",
    retell_call_id: "call_017", recording_url: "https://recordings.example.com/call_017.mp3", transcript_url: "https://transcripts.example.com/call_017.txt" },
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "689", procedure_date: "2024-07-22",
    attempt_number: 1, status: "patient_fine", started_at: "2024-07-24 11:00:00", duration_seconds: 202, language: "es",
    pain_score: 3, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Second-stage implant recovery proceeding well. Minimal discomfort and no complications reported.",
    retell_call_id: "call_018", recording_url: "https://recordings.example.com/call_018.mp3", transcript_url: "https://transcripts.example.com/call_018.txt" },
  # Priya Patel
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "419", procedure_date: "2024-05-08",
    attempt_number: 1, status: "escalated", started_at: "2024-05-10 09:00:00", duration_seconds: 367, language: "hi",
    pain_score: 7, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: false,
    escalation_triggered: true, escalation_reason: "Patient unclear on post-operative care instructions and reporting high pain (7/10) after emergency pulp extirpation. Escalated for clarification and review.",
    ai_summary: "High pain score and confusion regarding post-op instructions following emergency pulp extirpation. Escalated for practitioner follow-up.",
    retell_call_id: "call_019", recording_url: "https://recordings.example.com/call_019.mp3", transcript_url: "https://transcripts.example.com/call_019.txt" },
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "416", procedure_date: "2024-05-22",
    attempt_number: 1, status: "patient_fine", started_at: "2024-05-24 10:00:00", duration_seconds: 248, language: "hi",
    pain_score: 5, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Patient managing well after additional canal prep. Pain at a moderate level and reducing. Instructions now understood.",
    retell_call_id: "call_020", recording_url: "https://recordings.example.com/call_020.mp3", transcript_url: "https://transcripts.example.com/call_020.txt" },
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "418", procedure_date: "2024-06-05",
    attempt_number: 1, status: "patient_fine", started_at: "2024-06-07 10:00:00", duration_seconds: 187, language: "hi",
    pain_score: 3, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Comfortable recovery following root canal obturation of additional canal. No complications and healing on track.",
    retell_call_id: "call_021", recording_url: "https://recordings.example.com/call_021.mp3", transcript_url: "https://transcripts.example.com/call_021.txt" },
  # James O'Brien
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "323", procedure_date: "2024-03-25",
    attempt_number: 1, status: "patient_fine", started_at: "2024-03-27 14:00:00", duration_seconds: 298, language: "en",
    pain_score: 7, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Significant swelling and pain after impacted tooth removal, expected given procedure complexity. Medication being taken correctly.",
    retell_call_id: "call_022", recording_url: "https://recordings.example.com/call_022.mp3", transcript_url: "https://transcripts.example.com/call_022.txt" },
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "314", procedure_date: "2024-04-18",
    attempt_number: 1, status: "patient_fine", started_at: "2024-04-20 10:00:00", duration_seconds: 231, language: "en",
    pain_score: 5, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Post-surgical extraction swelling present but manageable. Patient following care instructions and recovering steadily.",
    retell_call_id: "call_023", recording_url: "https://recordings.example.com/call_023.mp3", transcript_url: "https://transcripts.example.com/call_023.txt" },
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "242", procedure_date: "2024-06-05",
    attempt_number: 1, status: "patient_fine", started_at: "2024-06-07 11:00:00", duration_seconds: 214, language: "en",
    pain_score: 4, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Patient recovering well after periodontal surgery. Discomfort is mild and manageable. Oral hygiene compliance confirmed.",
    retell_call_id: "call_024", recording_url: "https://recordings.example.com/call_024.mp3", transcript_url: "https://transcripts.example.com/call_024.txt" },
  # Fatima Al-Farsi
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "415", procedure_date: "2024-01-10",
    attempt_number: 1, status: "patient_fine", started_at: "2024-01-12 10:00:00", duration_seconds: 219, language: "ar",
    pain_score: 4, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Mild pain post root canal prep. Patient comfortable and compliant with all prescribed medications.",
    retell_call_id: "call_025", recording_url: "https://recordings.example.com/call_025.mp3", transcript_url: "https://transcripts.example.com/call_025.txt" },
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "431", procedure_date: "2024-02-14",
    attempt_number: 1, status: "patient_fine", started_at: "2024-02-16 10:00:00", duration_seconds: 237, language: "ar",
    pain_score: 5, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Recovery from periapical curettage on track. Moderate pain reported and being managed effectively with prescribed analgesia.",
    retell_call_id: "call_026", recording_url: "https://recordings.example.com/call_026.mp3", transcript_url: "https://transcripts.example.com/call_026.txt" },
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "432", procedure_date: "2024-03-28",
    attempt_number: 1, status: "escalated", started_at: "2024-03-30 11:00:00", duration_seconds: 318, language: "ar",
    pain_score: 6, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: true, escalation_reason: "Swelling and pain score of 6/10 two days post-apicectomy. Within borderline range — escalated for practitioner review to confirm normal healing.",
    ai_summary: "Swelling and elevated pain after apicectomy. Escalated for practitioner review as a precautionary measure.",
    retell_call_id: "call_027", recording_url: "https://recordings.example.com/call_027.mp3", transcript_url: "https://transcripts.example.com/call_027.txt" },
  # Yuki Tanaka
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "311", procedure_date: "2024-06-14",
    attempt_number: 1, status: "patient_fine", started_at: "2024-06-16 14:00:00", duration_seconds: 143, language: "ja",
    pain_score: 1, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Excellent recovery after simple extraction. Minimal discomfort and no complications. Patient healing very well.",
    retell_call_id: "call_028", recording_url: "https://recordings.example.com/call_028.mp3", transcript_url: "https://transcripts.example.com/call_028.txt" },
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "314", procedure_date: "2024-07-10",
    attempt_number: 1, status: "patient_fine", started_at: "2024-07-12 10:00:00", duration_seconds: 226, language: "ja",
    pain_score: 4, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Mild swelling after surgical extraction, consistent with normal healing. Patient following all post-op instructions.",
    retell_call_id: "call_029", recording_url: "https://recordings.example.com/call_029.mp3", transcript_url: "https://transcripts.example.com/call_029.txt" },
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "244", procedure_date: "2024-08-21",
    attempt_number: 1, status: "patient_fine", started_at: "2024-08-23 11:00:00", duration_seconds: 259, language: "ja",
    pain_score: 5, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Swelling present after block bone graft, expected for procedure type. Patient compliant and healing progressing normally.",
    retell_call_id: "call_030", recording_url: "https://recordings.example.com/call_030.mp3", transcript_url: "https://transcripts.example.com/call_030.txt" }
]

calls_with_outcomes_data.each do |attrs|
  patient = Patient.find_by!(
    first_name:  attrs[:first_name],
    last_name:   attrs[:last_name],
    practice_id: practice.id
  )

  completed_procedure = CompletedProcedure.find_by!(
    patient_id:     patient.id,
    procedure_code: attrs[:procedure_code],
    procedure_date: attrs[:procedure_date]
  )

  CallWithOutcome.find_or_create_by!(
    completed_procedure_id: completed_procedure.id,
    attempt_number:         attrs[:attempt_number]
  ) do |c|
    c.status                = attrs[:status]
    c.started_at            = attrs[:started_at]
    c.duration_seconds      = attrs[:duration_seconds]
    c.language              = attrs[:language]
    c.pain_score            = attrs[:pain_score]
    c.bleeding              = attrs[:bleeding]
    c.swelling              = attrs[:swelling]
    c.medication_compliant  = attrs[:medication_compliant]
    c.instructions_understood = attrs[:instructions_understood]
    c.escalation_triggered  = attrs[:escalation_triggered]
    c.escalation_reason     = attrs[:escalation_reason]
    c.ai_summary            = attrs[:ai_summary]
    c.retell_call_id        = attrs[:retell_call_id]
    c.recording_url         = attrs[:recording_url]
    c.transcript_url        = attrs[:transcript_url]
  end

  puts "CallWithOutcome: #{attrs[:procedure_code]} for #{patient.first_name} #{patient.last_name}"
end

ActiveRecord::Base.connection.reset_pk_sequence!("call_with_outcomes")

# Scheduled Calls — status call_scheduled, no clinical data recorded yet
scheduled_calls_data = [
  { first_name: "Maria",   last_name: "Santos",   procedure_code: "314", procedure_name: "Surgical extraction",                    procedure_date: "2024-09-15" },
  { first_name: "Wei",     last_name: "Zhang",    procedure_code: "431", procedure_name: "Periapical curettage",                   procedure_date: "2024-10-02" },
  { first_name: "Nguyen",  last_name: "Thi Lan",  procedure_code: "419", procedure_name: "Emergency pulp extirpation",             procedure_date: "2024-10-20" },
  { first_name: "Carlos",  last_name: "Rivera",   procedure_code: "241", procedure_name: "Periodontal surgery — 1–3 teeth",        procedure_date: "2024-11-05" },
  { first_name: "Amina",   last_name: "Hussain",  procedure_code: "432", procedure_name: "Apicectomy",                             procedure_date: "2024-11-18" },
  { first_name: "Yuki",    last_name: "Tanaka",   procedure_code: "416", procedure_name: "Root canal prep — additional canal",     procedure_date: "2024-12-03" }
]

scheduled_calls_data.each do |attrs|
  patient = Patient.find_by!(
    first_name:  attrs[:first_name],
    last_name:   attrs[:last_name],
    practice_id: practice.id
  )

  procedure = CompletedProcedure.find_or_create_by!(
    patient_id:     patient.id,
    procedure_code: attrs[:procedure_code],
    procedure_date: attrs[:procedure_date]
  ) do |cp|
    cp.procedure_name       = attrs[:procedure_name]
    cp.patient_phone_number = patient.phone_number
    cp.practice_id          = patient.practice_id
    cp.language             = patient.language
  end

  CallWithOutcome.find_or_create_by!(
    completed_procedure_id: procedure.id,
    attempt_number:         1
  ) do |c|
    c.status                  = "call_scheduled"
    c.language                = patient.language
    c.pain_score              = nil
    c.bleeding                = nil
    c.swelling                = nil
    c.instructions_understood = nil
    c.medication_compliant    = nil
    c.escalation_triggered    = false
    c.escalation_reason       = nil
    c.ai_summary              = nil
    c.started_at              = nil
    c.duration_seconds        = nil
    c.retell_call_id          = nil
    c.recording_url           = nil
    c.transcript_url          = nil
  end

  puts "Scheduled CallWithOutcome: #{attrs[:procedure_code]} for #{patient.first_name} #{patient.last_name}"
end

ActiveRecord::Base.connection.reset_pk_sequence!("completed_procedures")
