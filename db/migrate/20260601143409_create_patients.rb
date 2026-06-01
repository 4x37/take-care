class CreatePatients < ActiveRecord::Migration[8.1]
  def change
    create_table :patients do |t|
      t.references :practice, null: false, foreign_key: true
      t.string :name
      t.string :phone_number
      t.string :language
      t.boolean :opt_in

      t.timestamps
    end
  end
end
