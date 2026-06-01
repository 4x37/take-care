class CreateCompletedProcedures < ActiveRecord::Migration[8.1]
  def change
    create_table :completed_procedures do |t|
      t.references :practice, null: false, foreign_key: true
      t.references :patient, null: false, foreign_key: true
      t.string :procedure_code
      t.string :procedure_name
      t.string :patient_phone_number
      t.date :procedure_date
      t.string :language

      t.timestamps
    end
  end
end
