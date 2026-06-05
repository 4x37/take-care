class AddCallScheduledAtToCompletedProcedures < ActiveRecord::Migration[8.1]
  def change
    add_column :completed_procedures, :call_scheduled_at, :datetime
  end
end
