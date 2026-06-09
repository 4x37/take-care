class AddClinicManagerToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :clinic_manager, :boolean, default: false, null: false
    # Existing users were all created as practice owners
    User.update_all(clinic_manager: true)
  end
end
