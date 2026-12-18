class CreateJobAndInvoiceSnapshots < ActiveRecord::Migration[8.1]
  def change
    create_table :job_snapshots, id: :bigint do |t|
      t.bigint :job_id, null: false
      t.integer :issue_number
      t.bigint :quote_id
      t.string :client_company
      t.string :client_contact
      t.string :customer_reference
      t.string :customer_purchase_order
      t.string :project_site
      t.text :notes
      t.datetime :date_logged_in
      t.datetime :analysis_due
      t.datetime :report_due
      t.decimal :expected_value
      t.decimal :expected_premium
      t.datetime :extracted_at, null: false
    end

    create_table :job_samples do |t|
      t.references :job_snapshot, null: false, foreign_key: true
      t.bigint :source_sample_id, null: false
      t.string :sample_number
      t.string :customer_reference
      t.string :matrix_name
      t.string :condition
      t.string :location
      t.decimal :depth
      t.integer :on_hold
    end
    add_index :job_samples, [ :job_snapshot_id, :source_sample_id ], unique: true

    create_table :job_sample_tests do |t|
      t.references :job_sample, null: false, foreign_key: true
      t.bigint :source_test_id, null: false
      t.bigint :quote_item_id
      t.string :analysis
      t.string :technique
      t.string :matrix_name
    end

    create_table :invoice_snapshots, id: :bigint do |t|
      t.string :invoice_number
      t.string :invoice_prefix
      t.string :invoice_postfix
      t.integer :invoice_type
      t.datetime :when_invoiced
      t.decimal :invoiced_value
      t.decimal :invoiced_premium
      t.decimal :vat_rate
      t.decimal :minimum_charge
      t.string :currency_string
      t.string :client_company
      t.string :client_contact
      t.datetime :extracted_at, null: false
    end

    create_table :invoice_snapshot_items, id: :bigint do |t|
      t.references :invoice_snapshot, null: false, foreign_key: true
      t.decimal :quantity
      t.decimal :value
      t.string :description
      t.string :matrix_name
      t.string :technique
    end

    create_table :invoice_snapshot_jobs do |t|
      t.references :invoice_snapshot, null: false, foreign_key: true
      t.bigint :jobissue_id, null: false
      t.bigint :job_id, null: false
      t.integer :issue_number
    end
  end
end
