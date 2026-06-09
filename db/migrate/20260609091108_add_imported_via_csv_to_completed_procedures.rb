class AddImportedViaCsvToCompletedProcedures < ActiveRecord::Migration[8.1]
  def change
    add_column :completed_procedures, :imported_via_csv, :boolean, default: false
  end
end
