class CreatePractices < ActiveRecord::Migration[8.1]
  def change
    create_table :practices do |t|
      t.string :name
      t.string :display_name
      t.string :region
      t.string :timezone
      t.string :phone_number
      t.string :contact_email
      t.time :call_window_start
      t.time :call_window_end
      t.boolean :consent_confirmed
      t.datetime :terms_accepted_at
      t.boolean :ai_disclaimer_accepted

      t.timestamps
    end
  end
end
