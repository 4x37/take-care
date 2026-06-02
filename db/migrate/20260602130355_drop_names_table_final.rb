class DropNamesTableFinal < ActiveRecord::Migration[8.1]
  def change
    drop_table :names
  end
end
