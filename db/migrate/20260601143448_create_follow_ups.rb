class CreateFollowUps < ActiveRecord::Migration[8.1]
  def change
    create_table :follow_ups do |t|
      t.references :call_with_outcome, null: false, foreign_key: true
      t.references :patient, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.boolean :followed_up

      t.timestamps
    end
  end
end
