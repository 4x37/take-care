# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

practice = Practice.find_or_create_by!(name: "Dev Practice") do |p|
  p.display_name = "Dev Practice"
  p.timezone     = "UTC"
end

user = User.find_or_create_by!(email: "dev@takecare.com") do |u|
  u.password              = "password123"
  u.password_confirmation = "password123"
end

user.update!(practice: practice) if user.practice.nil?
