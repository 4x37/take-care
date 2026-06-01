class CreateCallWithOutcomes < ActiveRecord::Migration[8.1]
  def change
    create_table :call_with_outcomes do |t|
      t.references :completed_procedure, null: false, foreign_key: true
      t.string :retell_call_id
      t.string :language
      t.integer :status
      t.integer :attempt_number
      t.datetime :started_at
      t.integer :duration_seconds
      t.string :recording_url
      t.string :transcript_url
      t.integer :pain_score
      t.boolean :bleeding
      t.boolean :swelling
      t.boolean :medication_compliant
      t.boolean :instructions_understood
      t.boolean :escalation_triggered
      t.text :escalation_reason
      t.text :ai_summary

      t.timestamps
    end
  end
end
