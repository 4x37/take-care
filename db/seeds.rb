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
  end
  puts "User: #{user.email}"
end

# Patients
patients = [
  { name: "Maria Santos",    phone_number: "+61411000001", language: "en", opt_in: true },
  { name: "Wei Zhang",       phone_number: "+61411000002", language: "zh", opt_in: true },
  { name: "Nguyen Thi Lan",  phone_number: "+61411000003", language: "vi", opt_in: true },
  { name: "John Smith",      phone_number: "+61411000004", language: "en", opt_in: false },
  { name: "Amina Hussain",   phone_number: "+61411000005", language: "ar", opt_in: true },
  { name: "Carlos Rivera",   phone_number: "+61411000006", language: "es", opt_in: true },
  { name: "Priya Patel",     phone_number: "+61411000007", language: "hi", opt_in: true },
  { name: "James O'Brien",   phone_number: "+61411000008", language: "en", opt_in: false },
  { name: "Fatima Al-Farsi", phone_number: "+61411000009", language: "ar", opt_in: true },
  { name: "Yuki Tanaka",     phone_number: "+61411000010", language: "ja", opt_in: true }
]

patients.each do |attrs|
  patient = Patient.find_or_create_by!(phone_number: attrs[:phone_number], practice_id: practice.id) do |p|
    p.name = attrs[:name]
    p.language = attrs[:language]
    p.opt_in = attrs[:opt_in]
  end
  puts "Patient: #{patient.name}"
end
