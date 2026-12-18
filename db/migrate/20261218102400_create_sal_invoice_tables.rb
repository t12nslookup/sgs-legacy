class CreateSalInvoiceTables < ActiveRecord::Migration[8.1]
  def up
    create_table "sal.invoices", id: false do |t|
      t.decimal :invoice_id, precision: 38, scale: 0, null: false
      t.string :actioner, limit: 240, null: false
      t.datetime :when_invoiced, precision: 0, null: false
      t.decimal :invoiced_value, null: false
      t.decimal :invoiced_premium, null: false
      t.decimal :jsn_state_id, precision: 38, scale: 0, null: false
      t.decimal :invoice_invoice_id, precision: 38, scale: 0
      t.decimal :invtype_invoice_type_id
      t.decimal :cntct_contact_id, precision: 38, scale: 0
      t.decimal :send_invoice_to, precision: 38, scale: 0
      t.decimal :wave_premium
      t.decimal :minimum_charge
      t.decimal :vat_rate
      t.decimal :invoice_currency_id, precision: 38, scale: 0
      t.decimal :display_currency_id, precision: 38, scale: 0
      t.decimal :invoicecontact
      t.decimal :showsamples
      t.decimal :invoice_query_number
      t.decimal :invoice_number
      t.string :invoice_prefix, limit: 6
      t.string :invoice_postfix, limit: 6
      t.decimal :working_days
      t.datetime :last_seen, precision: 0
      t.decimal :minimum_sample
      t.decimal :minimum_adjustment
    end
    execute "ALTER TABLE sal.invoices ADD PRIMARY KEY (invoice_id)"

    create_table "sal.invoice_items", id: false do |t|
      t.decimal :invoice_item_id, precision: 38, scale: 0, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.string :actioner, limit: 240, null: false
      t.datetime :when_created, precision: 0, null: false
      t.decimal :invitem_count, null: false
      t.decimal :value, null: false
      t.decimal :testnname_test_and_name_id, precision: 38, scale: 0, null: false
      t.decimal :invoice_invoice_id, precision: 38, scale: 0, null: false
      t.decimal :quoteitem_item_id, precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.invoice_items ADD PRIMARY KEY (invoice_item_id)"

    create_table "sal.invoices_to_jobs", id: false do |t|
      t.decimal :invoice_to_job_id, precision: 38, scale: 0, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.string :actioner, limit: 240, null: false
      t.datetime :whencreated, precision: 0, null: false
      t.decimal :invoice_invoice_id, precision: 38, scale: 0, null: false
      t.decimal :jobissue_jobissue_id, precision: 38, scale: 0, null: false
      t.decimal :combined, precision: 38, scale: 0
      t.decimal :associated_invoice, precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.invoices_to_jobs ADD PRIMARY KEY (invoice_to_job_id)"

    add_foreign_key "sal.invoices", "sal.invoices", column: :invoice_invoice_id, primary_key: :invoice_id, name: "invoice_invoice_fk"
    add_foreign_key "sal.invoice_items", "sal.invoices", column: :invoice_invoice_id, primary_key: :invoice_id, name: "invitem_invoice_fk"
    add_foreign_key "sal.invoice_items", "sal.tests_and_names", column: :testnname_test_and_name_id, primary_key: :test_and_name_id, name: "invitem_testnname_fk"
    add_foreign_key "sal.invoice_items", "sal.quote_items", column: :quoteitem_item_id, primary_key: :item_id, name: "sys_c0027518"
    add_foreign_key "sal.invoices_to_jobs", "sal.invoices", column: :invoice_invoice_id, primary_key: :invoice_id, name: "invtojob_invoice_fk"
    add_foreign_key "sal.invoices_to_jobs", "sal.invoices", column: :associated_invoice, primary_key: :invoice_id, name: "invtojob_invoice_fk2"
    add_foreign_key "sal.invoices_to_jobs", "sal.jobissue", column: :jobissue_jobissue_id, primary_key: :jobissue_id, name: "invtojob_jobissue_fk"
    add_index "sal.invoice_items", :invoice_invoice_id, name: "archive_invoice_items_invoice"
    add_index "sal.invoices_to_jobs", :invoice_invoice_id, name: "archive_invoices_to_jobs_invoice"
    add_index "sal.invoices_to_jobs", :jobissue_jobissue_id, name: "archive_invoices_to_jobs_jobissue"

    if Rails.env.development?
      execute "GRANT SELECT ON sal.invoices, sal.invoice_items, sal.invoices_to_jobs TO sgs_quote_pilot_reader"
    end
  end

  def down
    drop_table "sal.invoices_to_jobs"
    drop_table "sal.invoice_items"
    drop_table "sal.invoices"
  end
end
