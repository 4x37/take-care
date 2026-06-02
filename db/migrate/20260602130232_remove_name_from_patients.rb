class RemoveNameFromPatients < ActiveRecord::Migration[8.1]
  def change
    remove_column :patients, :name, :string
  end
end
