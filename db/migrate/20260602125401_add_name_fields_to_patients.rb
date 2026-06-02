class AddNameFieldsToPatients < ActiveRecord::Migration[8.1]
  def change
    add_column :patients, :first_name, :string
    add_column :patients, :last_name, :string
    add_column :patients, :date_of_birth, :date
    remove_column :patients, :name, :string
  end
end
