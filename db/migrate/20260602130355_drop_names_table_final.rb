class DropNamesTableFinal < ActiveRecord::Migration[8.1]
  def change
    drop_table :names, if_exists: true
  end
end
