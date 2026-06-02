class AddPracticeIdToUsers < ActiveRecord::Migration[8.1]
  def change
    add_reference :users, :practice, null: true, foreign_key: true
  end
end
