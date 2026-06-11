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
practice = Practice.find_or_create_by!(name: "Smile City Dental Clinic") do |p|
  p.display_name = "Smile City Dental Clinic"
  p.contact_email = "admin@example.com"
  p.phone_number = "+34 978364765"
  p.region = "Barcelona"
  p.timezone = "Europe/Madrid"
  p.call_window_start = nil
  p.call_window_end = nil
  p.consent_confirmed = true
  p.ai_disclaimer_accepted = true
  p.terms_accepted_at = Time.current
end

puts "Practice: #{practice.display_name}"

staff = [
  { email: "demo@lewagon.com",       password: "123123" },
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
  { first_name: "Maria",   last_name: "Santos",    date_of_birth: "1985-03-12", procedure_code: "415", procedure_name: "Root canal prep — one canal",   procedure_date: "2026-06-08" },
  { first_name: "Wei",     last_name: "Zhang",     date_of_birth: "1990-07-24", procedure_code: "311", procedure_name: "Simple extraction",              procedure_date: "2026-06-08" },
  { first_name: "Nguyen",  last_name: "Thi Lan",   date_of_birth: "1978-11-05", procedure_code: "322", procedure_name: "Impacted tooth removal",         procedure_date: "2026-06-08" },
  { first_name: "John",    last_name: "Smith",     date_of_birth: "1965-01-30", procedure_code: "419", procedure_name: "Emergency pulp extirpation",     procedure_date: "2026-06-09" },
  { first_name: "Amina",   last_name: "Hussain",   date_of_birth: "1992-06-18", procedure_code: "311", procedure_name: "Simple extraction",              procedure_date: "2026-06-09" },
  { first_name: "Carlos",  last_name: "Rivera",    date_of_birth: "1988-09-02", procedure_code: "314", procedure_name: "Surgical extraction",            procedure_date: "2026-06-09" },
  { first_name: "Priya",   last_name: "Patel",     date_of_birth: "1995-04-14", procedure_code: "419", procedure_name: "Emergency pulp extirpation",     procedure_date: "2026-06-10" },
  { first_name: "James",   last_name: "O'Brien",   date_of_birth: "1970-12-08", procedure_code: "323", procedure_name: "Impacted tooth removal",         procedure_date: "2026-06-10" },
  { first_name: "Fatima",  last_name: "Al-Farsi",  date_of_birth: "1983-08-27", procedure_code: "415", procedure_name: "Root canal prep — one canal",   procedure_date: "2026-06-10" },
  { first_name: "Yuki",    last_name: "Tanaka",    date_of_birth: "1997-02-19", procedure_code: "311", procedure_name: "Simple extraction",              procedure_date: "2026-06-11" },
  { first_name: "Sofia",   last_name: "Garcia",    date_of_birth: "1991-05-08", procedure_code: "311", procedure_name: "Simple extraction",              procedure_date: "2026-06-11" },
  { first_name: "Miguel",  last_name: "Hernandez", date_of_birth: "1984-11-22", procedure_code: "322", procedure_name: "Impacted tooth removal",         procedure_date: "2026-06-11" },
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
calls_data = [
  { first_name: "Maria",   last_name: "Santos",    procedure_code: "415", procedure_date: "2026-06-08",
    status: "patient_fine",  started_at: "2026-06-09 09:00:00", duration_seconds: 195,
    pain_score: 2, bleeding: false, swelling: false, medication_compliant: true,  instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Patient recovering well after root canal prep. Minimal pain reported and no signs of infection." },
  { first_name: "Wei",     last_name: "Zhang",     procedure_code: "311", procedure_date: "2026-06-08",
    status: "no_answer",     started_at: "2026-06-09 10:00:00", duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil },
  { first_name: "Nguyen",  last_name: "Thi Lan",   procedure_code: "322", procedure_date: "2026-06-08",
    status: "escalated",     started_at: "2026-06-09 11:00:00", duration_seconds: 240,
    pain_score: 8, bleeding: true,  swelling: true,  medication_compliant: false, instructions_understood: false,
    escalation_triggered: true,  escalation_reason: "Severe pain and bleeding reported post impacted tooth removal.",
    ai_summary: "Patient reported high pain score, bleeding and swelling. Escalated for urgent clinical review." },
  { first_name: "John",    last_name: "Smith",     procedure_code: "419", procedure_date: "2026-06-09",
    status: "escalated",     started_at: "2026-06-10 09:00:00", duration_seconds: 210,
    pain_score: 9, bleeding: true,  swelling: false, medication_compliant: true,  instructions_understood: true,
    escalation_triggered: true,  escalation_reason: "Severe pain following emergency pulp extirpation.",
    ai_summary: "Patient in significant discomfort with high pain score. Escalated for same-day review." },
  { first_name: "Amina",   last_name: "Hussain",   procedure_code: "311", procedure_date: "2026-06-09",
    status: "patient_fine",  started_at: "2026-06-10 10:00:00", duration_seconds: 180,
    pain_score: 3, bleeding: false, swelling: false, medication_compliant: true,  instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Straightforward recovery following simple extraction. Patient comfortable and compliant." },
  { first_name: "Carlos",  last_name: "Rivera",    procedure_code: "314", procedure_date: "2026-06-09",
    status: "no_answer",     started_at: "2026-06-10 11:00:00", duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil },
  { first_name: "Priya",   last_name: "Patel",     procedure_code: "419", procedure_date: "2026-06-10",
    status: "escalated",     started_at: "2026-06-11 09:00:00", duration_seconds: 220,
    pain_score: 8, bleeding: false, swelling: true,  medication_compliant: true,  instructions_understood: false,
    escalation_triggered: true,  escalation_reason: "Significant swelling and confusion about post-op instructions.",
    ai_summary: "Patient reported marked swelling and was unclear on medication instructions. Escalated for follow-up." },
  { first_name: "James",   last_name: "O'Brien",   procedure_code: "323", procedure_date: "2026-06-10",
    status: "no_answer",     started_at: "2026-06-11 10:00:00", duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil },
  { first_name: "Fatima",  last_name: "Al-Farsi",  procedure_code: "415", procedure_date: "2026-06-10",
    status: "patient_fine",  started_at: "2026-06-11 11:00:00", duration_seconds: 200,
    pain_score: 2, bleeding: false, swelling: false, medication_compliant: true,  instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Patient healing well after root canal prep. No concerns raised." },
  { first_name: "Yuki",    last_name: "Tanaka",    procedure_code: "311", procedure_date: "2026-06-11",
    status: "patient_fine",  started_at: "2026-06-11 14:00:00", duration_seconds: 175,
    pain_score: 1, bleeding: false, swelling: false, medication_compliant: true,  instructions_understood: true,
    escalation_triggered: false, escalation_reason: nil,
    ai_summary: "Excellent recovery following simple extraction. Minimal discomfort and fully compliant." },
  { first_name: "Sofia",   last_name: "Garcia",    procedure_code: "311", procedure_date: "2026-06-11",
    status: "no_answer",     started_at: "2026-06-11 15:00:00", duration_seconds: nil,
    pain_score: nil, bleeding: nil, swelling: nil, medication_compliant: nil, instructions_understood: nil,
    escalation_triggered: false, escalation_reason: nil, ai_summary: nil },
  { first_name: "Miguel",  last_name: "Hernandez", procedure_code: "322", procedure_date: "2026-06-11",
    status: "escalated",     started_at: "2026-06-11 16:00:00", duration_seconds: 230,
    pain_score: 7, bleeding: true,  swelling: true,  medication_compliant: false, instructions_understood: true,
    escalation_triggered: true,  escalation_reason: "Bleeding and swelling reported after impacted tooth removal.",
    ai_summary: "Patient reported ongoing bleeding and swelling. Not taking prescribed medication. Escalated." },
]

calls_data.each do |attrs|
  patient = Patient.find_by!(first_name: attrs[:first_name], last_name: attrs[:last_name], practice_id: practice.id)
  procedure = CompletedProcedure.find_by!(patient_id: patient.id, procedure_code: attrs[:procedure_code], procedure_date: attrs[:procedure_date])

  CallWithOutcome.find_or_create_by!(completed_procedure_id: procedure.id, attempt_number: 1) do |c|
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
  end

  puts "CallWithOutcome (#{attrs[:status]}): #{attrs[:procedure_code]} for #{attrs[:first_name]} #{attrs[:last_name]}"
end

ActiveRecord::Base.connection.reset_pk_sequence!("call_with_outcomes")

# Follow-ups for escalated calls
escalated_calls = [
  { first_name: "Nguyen", last_name: "Thi Lan",   procedure_code: "322", procedure_date: "2026-06-08" },
  { first_name: "John",   last_name: "Smith",      procedure_code: "419", procedure_date: "2026-06-09" },
  { first_name: "Priya",  last_name: "Patel",      procedure_code: "419", procedure_date: "2026-06-10" },
  { first_name: "Miguel", last_name: "Hernandez",  procedure_code: "322", procedure_date: "2026-06-11" },
]

escalated_calls.each do |attrs|
  patient   = Patient.find_by!(first_name: attrs[:first_name], last_name: attrs[:last_name], practice_id: practice.id)
  procedure = CompletedProcedure.find_by!(patient_id: patient.id, procedure_code: attrs[:procedure_code], procedure_date: attrs[:procedure_date])
  call      = CallWithOutcome.find_by!(completed_procedure_id: procedure.id)

  FollowUp.find_or_create_by!(call_with_outcome: call) do |f|
    f.patient_id  = patient.id
    f.followed_up = false
  end

  puts "FollowUp: #{attrs[:procedure_code]} for #{attrs[:first_name]} #{attrs[:last_name]}"
end

ActiveRecord::Base.connection.reset_pk_sequence!("completed_procedures")
