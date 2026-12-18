class AddSourceQuoteStateToQuoteSnapshots < ActiveRecord::Migration[8.1]
  def change
    add_column :quote_snapshots, :source_attempt_state_id, :bigint
    add_column :quote_snapshots, :source_state_code, :integer
    add_column :quote_snapshots, :source_state_name, :string
    add_column :quote_snapshots, :source_current_attempt_id, :bigint
  end
end
