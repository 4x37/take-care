class AddConversationHistoryToCallWithOutcomes < ActiveRecord::Migration[8.1]
  def change
    add_column :call_with_outcomes, :conversation_history, :jsonb, default: []
  end
end
