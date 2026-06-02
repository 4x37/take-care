puts "Seeding database..."

practice = Practice.find_or_create_by!(name: "Take Care Dental") do |p|
  p.display_name = "Take Care Dental"
  p.contact_email = "info@takedental.com"
  p.timezone = "America/New_York"
end

User.find_or_create_by!(email: "admin@takecare.com") do |u|
  u.password              = "password123"
  u.password_confirmation = "password123"
  u.practice              = practice
end

patients = [
  { name: "Michael Thorne",  phone_number: "555-001-0001", language: "English" },
  { name: "Elena Rodriguez", phone_number: "555-001-0002", language: "Spanish" },
  { name: "Sarah Jenkins",   phone_number: "555-001-0003", language: "English" },
  { name: "David Wu",        phone_number: "555-001-0004", language: "Mandarin" }
].map do |data|
  practice.patients.find_or_create_by!(phone_number: data[:phone_number]) do |p|
    p.name     = data[:name]
    p.language = data[:language]
    p.opt_in   = true
  end
end

procedures = [
  { patient: patients[0], procedure_name: "Root Canal",         language: "English" },
  { patient: patients[1], procedure_name: "Wisdom Extraction",  language: "Spanish" },
  { patient: patients[2], procedure_name: "Dental Implant",     language: "English" },
  { patient: patients[3], procedure_name: "Crown Prep",         language: "Mandarin" }
].map do |data|
  CompletedProcedure.find_or_create_by!(patient: data[:patient], procedure_date: Date.today) do |cp|
    cp.practice              = practice
    cp.procedure_name        = data[:procedure_name]
    cp.language              = data[:language]
    cp.patient_phone_number  = data[:patient].phone_number
  end
end

# Elena — in progress (status 1)
CallWithOutcome.find_or_create_by!(completed_procedure: procedures[1]) do |c|
  c.status         = 1
  c.language       = "Spanish"
  c.attempt_number = 1
end

# Sarah — rescheduled (status 3)
CallWithOutcome.find_or_create_by!(completed_procedure: procedures[2]) do |c|
  c.status         = 3
  c.language       = "English"
  c.attempt_number = 1
end

puts "Done!"
puts "Login: admin@takecare.com / password123"
