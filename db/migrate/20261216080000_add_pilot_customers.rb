class AddPilotCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :archive_customers, primary_key: :company_id do |t|
      t.string :name, null: false
    end

    [ :quote_snapshots, :job_snapshots, :invoice_snapshots ].each do |table|
      add_column table, :customer_id, :bigint
      add_column table, :customer_branch_id, :bigint
      add_index table, :customer_id
      add_foreign_key table, :archive_customers, column: :customer_id, primary_key: :company_id
    end
  end
end
