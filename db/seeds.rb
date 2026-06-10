# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Clear existing call/procedure/patient data so seeds are idempotent on re-run
FollowUp.delete_all
CallWithOutcome.delete_all
CompletedProcedure.delete_all
Patient.delete_all
puts "Cleared existing patients, procedures, calls and follow-ups"

# ── Practice 1: Smile & Dial Dental Clinic ───────────────
practice = Practice.find_or_create_by!(name: "Smile & Dial Dental Clinic") do |p|
  p.display_name = "Smile & Dial"
  p.contact_email = "admin@example.com"
  p.phone_number = "+61412345678"
  p.region = "NSW"
  p.timezone = "Australia/Sydney"
  p.call_window_start = nil
  p.call_window_end = nil
  p.consent_confirmed = true
  p.ai_disclaimer_accepted = true
  p.terms_accepted_at = Time.current
end

puts "Practice: #{practice.display_name}"

staff = [
  { email: "admin@example.com",       password: "123123" },
  { email: "staff@example.com",       password: "123123" },
  { email: "smileclinic@example.com", password: "123123" }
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

# ── Practice 2: Bright Smile Dental ──────────────────────
practice2 = Practice.find_or_create_by!(name: "Bright Smile Dental") do |p|
  p.display_name = "Bright Smile"
  p.contact_email = "hello@brightsmile.example.com"
  p.phone_number = "+61398765432"
  p.region = "VIC"
  p.timezone = "Australia/Melbourne"
  p.call_window_start = nil
  p.call_window_end = nil
  p.consent_confirmed = true
  p.ai_disclaimer_accepted = true
  p.terms_accepted_at = Time.current
end

puts "Practice: #{practice2.display_name}"

brightsmile_staff = [
  { email: "brightsmile@example.com", password: "123123" }
]

brightsmile_staff.each do |attrs|
  user = User.find_or_create_by!(email: attrs[:email]) do |u|
    u.password = attrs[:password]
    u.password_confirmation = attrs[:password]
    u.practice = practice2
  end
  user.update!(practice: practice2) if user.practice.nil?
  puts "User: #{user.email}"
end

# Patients
patients = [
  { id: 1,  first_name: "Maria",    last_name: "Santos",    phone_number: "+61411000001", language: "en", opt_in: true,  date_of_birth: "1985-03-12", practice_id: practice.id },
  { id: 2,  first_name: "Wei",      last_name: "Zhang",     phone_number: "+61411000002", language: "zh", opt_in: true,  date_of_birth: "1990-07-24", practice_id: practice.id },
  { id: 3,  first_name: "Nguyen",   last_name: "Thi Lan",   phone_number: "+61411000003", language: "zh", opt_in: true,  date_of_birth: "1978-11-05", practice_id: practice.id },
  { id: 4,  first_name: "John",     last_name: "Smith",     phone_number: "+61411000004", language: "en", opt_in: false, date_of_birth: "1965-01-30", practice_id: practice.id },
  { id: 5,  first_name: "Amina",    last_name: "Hussain",   phone_number: "+61411000005", language: "en", opt_in: true,  date_of_birth: "1992-06-18", practice_id: practice.id },
  { id: 6,  first_name: "Carlos",   last_name: "Rivera",    phone_number: "+61411000006", language: "en", opt_in: true,  date_of_birth: "1988-09-02", practice_id: practice.id },
  { id: 7,  first_name: "Priya",    last_name: "Patel",     phone_number: "+61411000007", language: "zh", opt_in: true,  date_of_birth: "1995-04-14", practice_id: practice.id },
  { id: 8,  first_name: "James",    last_name: "O'Brien",   phone_number: "+61411000008", language: "en", opt_in: false, date_of_birth: "1970-12-08", practice_id: practice.id },
  { id: 9,  first_name: "Fatima",   last_name: "Al-Farsi",  phone_number: "+61411000009", language: "en", opt_in: true,  date_of_birth: "1983-08-27", practice_id: practice.id },
  { id: 10, first_name: "Yuki",     last_name: "Tanaka",    phone_number: "+61411000010", language: "zh", opt_in: true,  date_of_birth: "1997-02-19", practice_id: practice.id },
  { id: 11, first_name: "Sofia",    last_name: "Garcia",    phone_number: "+61411000011", language: "es", opt_in: true,  date_of_birth: "1991-05-08", practice_id: practice.id },
  { id: 12, first_name: "Miguel",   last_name: "Hernandez", phone_number: "+61411000012", language: "es", opt_in: true,  date_of_birth: "1984-11-22", practice_id: practice.id }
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
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "415", procedure_name: "Root canal prep — one canal",              procedure_date: "2026-06-06" },
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "417", procedure_name: "Root canal obturation — one canal",        procedure_date: "2026-06-07" },
  { first_name: "Maria",   last_name: "Santos",   date_of_birth: "1985-03-12", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2026-06-08" },
  # Wei Zhang
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2026-06-06" },
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "243", procedure_name: "Bone graft — per tooth or implant",        procedure_date: "2026-06-06" },
  { first_name: "Wei",     last_name: "Zhang",    date_of_birth: "1990-07-24", procedure_code: "688", procedure_name: "Implant — single stage",                   procedure_date: "2026-06-08" },
  # Nguyen Thi Lan
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "322", procedure_name: "Impacted tooth removal",                   procedure_date: "2026-06-06" },
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "243", procedure_name: "Bone graft — per tooth or implant",        procedure_date: "2026-06-06" },
  { first_name: "Nguyen",  last_name: "Thi Lan",  date_of_birth: "1978-11-05", procedure_code: "246", procedure_name: "Sinus lift — trans-alveolar",              procedure_date: "2026-06-08" },
  # John Smith
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "419", procedure_name: "Emergency pulp extirpation",               procedure_date: "2026-06-07" },
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "415", procedure_name: "Root canal prep — one canal",              procedure_date: "2026-06-08" },
  { first_name: "John",    last_name: "Smith",    date_of_birth: "1965-01-30", procedure_code: "417", procedure_name: "Root canal obturation — one canal",        procedure_date: "2026-06-09" },
  # Amina Hussain
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2026-06-07" },
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "684", procedure_name: "Implant — first stage two-stage",          procedure_date: "2026-06-08" },
  { first_name: "Amina",   last_name: "Hussain",  date_of_birth: "1992-06-18", procedure_code: "247", procedure_name: "Sinus lift — lateral wall",                procedure_date: "2026-06-09" },
  # Carlos Rivera
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "314", procedure_name: "Surgical extraction",                      procedure_date: "2026-06-07" },
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "243", procedure_name: "Bone graft — per tooth or implant",        procedure_date: "2026-06-08" },
  { first_name: "Carlos",  last_name: "Rivera",   date_of_birth: "1988-09-02", procedure_code: "689", procedure_name: "Implant — second stage",                   procedure_date: "2026-06-09" },
  # Priya Patel
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "419", procedure_name: "Emergency pulp extirpation",               procedure_date: "2026-06-07" },
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "416", procedure_name: "Root canal prep — additional canal",       procedure_date: "2026-06-08" },
  { first_name: "Priya",   last_name: "Patel",    date_of_birth: "1995-04-14", procedure_code: "418", procedure_name: "Root canal obturation — additional canal", procedure_date: "2026-06-09" },
  # James O'Brien
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "323", procedure_name: "Impacted tooth removal",                   procedure_date: "2026-06-07" },
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "324", procedure_name: "Surgical extraction",                      procedure_date: "2026-06-07" },
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "314", procedure_name: "Surgical extraction",                      procedure_date: "2026-06-08" },
  { first_name: "James",   last_name: "O'Brien",  date_of_birth: "1970-12-08", procedure_code: "242", procedure_name: "Periodontal surgery — 4+ teeth",           procedure_date: "2026-06-08" },
  # Fatima Al-Farsi
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "415", procedure_name: "Root canal prep — one canal",              procedure_date: "2026-06-07" },
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "431", procedure_name: "Periapical curettage",                     procedure_date: "2026-06-08" },
  { first_name: "Fatima",  last_name: "Al-Farsi", date_of_birth: "1983-08-27", procedure_code: "432", procedure_name: "Apicectomy",                               procedure_date: "2026-06-09" },
  # Yuki Tanaka
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2026-06-07" },
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "314", procedure_name: "Surgical extraction",                      procedure_date: "2026-06-08" },
  { first_name: "Yuki",    last_name: "Tanaka",   date_of_birth: "1997-02-19", procedure_code: "244", procedure_name: "Bone graft — block",                       procedure_date: "2026-06-08" },
  # Sofia Garcia (es)
  { first_name: "Sofia",   last_name: "Garcia",   date_of_birth: "1991-05-08", procedure_code: "311", procedure_name: "Simple extraction",                        procedure_date: "2026-06-07" },
  { first_name: "Sofia",   last_name: "Garcia",   date_of_birth: "1991-05-08", procedure_code: "684", procedure_name: "Implant — first stage two-stage",          procedure_date: "2026-06-08" },
  # Miguel Hernandez (es)
  { first_name: "Miguel",  last_name: "Hernandez", date_of_birth: "1984-11-22", procedure_code: "322", procedure_name: "Impacted tooth removal",                  procedure_date: "2026-06-07" },
  { first_name: "Miguel",  last_name: "Hernandez", date_of_birth: "1984-11-22", procedure_code: "243", procedure_name: "Bone graft — per tooth or implant",       procedure_date: "2026-06-08" },
  { first_name: "Miguel",  last_name: "Hernandez", date_of_birth: "1984-11-22", procedure_code: "415", procedure_name: "Root canal prep — one canal",             procedure_date: "2026-06-09" }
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

# Calls with Outcomes — one per patient, mixed statuses
calls_with_outcomes_data = []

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
    c.status                  = attrs[:status]
    c.started_at              = attrs[:started_at]
    c.duration_seconds        = attrs[:duration_seconds]
    c.language                = attrs[:language]
    c.pain_score              = attrs[:pain_score]
    c.bleeding                = attrs[:bleeding]
    c.swelling                = attrs[:swelling]
    c.medication_compliant    = attrs[:medication_compliant]
    c.instructions_understood = attrs[:instructions_understood]
    c.escalation_triggered    = attrs[:escalation_triggered]
    c.escalation_reason       = attrs[:escalation_reason]
    c.ai_summary              = attrs[:ai_summary]
    c.retell_call_id          = attrs[:retell_call_id]
    c.recording_url           = attrs[:recording_url]
    c.transcript_url          = attrs[:transcript_url]
  end

  puts "CallWithOutcome: #{attrs[:procedure_code]} for #{patient.first_name} #{patient.last_name}"
end

ActiveRecord::Base.connection.reset_pk_sequence!("call_with_outcomes")

# Follow-ups for escalated calls — un-actioned alerts (followed_up: false)
escalated_calls = [
  { first_name: "John",   last_name: "Smith",     procedure_code: "419", procedure_date: "2026-06-07" },
  { first_name: "Amina",  last_name: "Hussain",   procedure_code: "247", procedure_date: "2026-06-09" },
  { first_name: "Priya",  last_name: "Patel",     procedure_code: "419", procedure_date: "2026-06-07" },
  { first_name: "Miguel", last_name: "Hernandez", procedure_code: "322", procedure_date: "2026-06-07" }
]

escalated_calls.each do |attrs|
  patient = Patient.find_by!(first_name: attrs[:first_name], last_name: attrs[:last_name], practice_id: practice.id)
  procedure = CompletedProcedure.find_by!(patient_id: patient.id, procedure_code: attrs[:procedure_code], procedure_date: attrs[:procedure_date])
  call = CallWithOutcome.find_by!(completed_procedure_id: procedure.id)

  FollowUp.find_or_create_by!(call_with_outcome: call) do |f|
    f.patient_id  = patient.id
    f.followed_up = false
  end

  puts "FollowUp: #{attrs[:procedure_code]} for #{patient.first_name} #{patient.last_name}"
end

# Pipeline calls — call_scheduled for today's procedures, outcomes for older ones
pipeline_calls_data = [
  # call_scheduled: procedure date today (June 9)
  { first_name: "Maria",  last_name: "Santos",   procedure_code: "314", procedure_name: "Surgical extraction",
    procedure_date: "2026-06-09", status: "call_scheduled", started_at: nil, duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil, retell_call_id: nil, recording_url: nil, transcript_url: nil },
  { first_name: "Amina",  last_name: "Hussain",  procedure_code: "432", procedure_name: "Apicectomy",
    procedure_date: "2026-06-09", status: "call_scheduled", started_at: nil, duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil, retell_call_id: nil, recording_url: nil, transcript_url: nil },
  { first_name: "Yuki",   last_name: "Tanaka",   procedure_code: "416", procedure_name: "Root canal prep — additional canal",
    procedure_date: "2026-06-09", status: "call_scheduled", started_at: nil, duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil, retell_call_id: nil, recording_url: nil, transcript_url: nil },
  # patient_fine: recently completed calls
  { first_name: "Wei",    last_name: "Zhang",    procedure_code: "431", procedure_name: "Periapical curettage",
    procedure_date: "2026-06-08", status: "patient_fine", started_at: "2026-06-09 10:00:00", duration_seconds: 210,
    pain_score: 3, bleeding: false, swelling: false, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Comfortable recovery following periapical curettage. Minimal discomfort reported and healing on track.",
    retell_call_id: "call_p01", recording_url: "https://recordings.example.com/call_p01.mp3", transcript_url: "https://transcripts.example.com/call_p01.txt" },
  { first_name: "Carlos", last_name: "Rivera",   procedure_code: "241", procedure_name: "Periodontal surgery — 1–3 teeth",
    procedure_date: "2026-06-08", status: "patient_fine", started_at: "2026-06-09 11:00:00", duration_seconds: 188,
    pain_score: 4, bleeding: false, swelling: true, medication_compliant: true, instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Post-op swelling within expected range after periodontal surgery. Patient compliant and recovering steadily.",
    retell_call_id: "call_p02", recording_url: "https://recordings.example.com/call_p02.mp3", transcript_url: "https://transcripts.example.com/call_p02.txt" },
  # call_scheduled: Spanish patients
  { first_name: "Sofia",  last_name: "Garcia",   procedure_code: "684", procedure_name: "Implant — first stage two-stage",
    procedure_date: "2026-06-09", status: "call_scheduled", started_at: nil, duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil, retell_call_id: nil, recording_url: nil, transcript_url: nil },
  { first_name: "Miguel", last_name: "Hernandez", procedure_code: "415", procedure_name: "Root canal prep — one canal",
    procedure_date: "2026-06-09", status: "call_scheduled", started_at: nil, duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil, retell_call_id: nil, recording_url: nil, transcript_url: nil },
  # no_answer: recent missed call
  { first_name: "Nguyen", last_name: "Thi Lan",  procedure_code: "419", procedure_name: "Emergency pulp extirpation",
    procedure_date: "2026-06-08", status: "no_answer", started_at: "2026-06-09 09:00:00", duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil, retell_call_id: nil, recording_url: nil, transcript_url: nil }
]

pipeline_calls_data.each do |attrs|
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
    c.status                  = attrs[:status]
    c.language                = patient.language
    c.started_at              = attrs[:started_at]
    c.duration_seconds        = attrs[:duration_seconds]
    c.pain_score              = attrs[:pain_score]
    c.bleeding                = attrs[:bleeding]
    c.swelling                = attrs[:swelling]
    c.medication_compliant    = attrs[:medication_compliant]
    c.instructions_understood = attrs[:instructions_understood]
    c.escalation_triggered    = attrs[:escalation_triggered]
    c.escalation_reason       = attrs[:escalation_reason]
    c.ai_summary              = attrs[:ai_summary]
    c.retell_call_id          = attrs[:retell_call_id]
    c.recording_url           = attrs[:recording_url]
    c.transcript_url          = attrs[:transcript_url]
  end

  puts "Pipeline CallWithOutcome (#{attrs[:status]}): #{attrs[:procedure_code]} for #{patient.first_name} #{patient.last_name}"
end

ActiveRecord::Base.connection.reset_pk_sequence!("completed_procedures")
