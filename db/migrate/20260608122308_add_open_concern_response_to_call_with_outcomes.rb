class AddOpenConcernResponseToCallWithOutcomes < ActiveRecord::Migration[8.1]
  def change
    add_column :call_with_outcomes, :open_concern_response, :text
  end
end
