class CreateSalMicroReviewTables < ActiveRecord::Migration[8.1]
  def up
    create_table "sal.barcodefield", id: false do |t|
      t.decimal :barcodefield_id, null: false
      t.string :name, limit: 40
      t.string :barcode, limit: 10, null: false
      t.decimal :expired, null: false
      t.decimal :editable
      t.decimal :barcodefield_type_id
      t.decimal :hidden
    end
    execute "ALTER TABLE sal.barcodefield ADD PRIMARY KEY (barcodefield_id)"

    create_table "sal.sample_classification", id: false do |t|
      t.decimal :class_id, precision: 38, scale: 0, null: false
      t.string :description, limit: 240, null: false
      t.string :ags_code, limit: 240, null: false
      t.decimal :com_branch_id, precision: 38, scale: 0, null: false
      t.decimal :classgroup_group_id, precision: 38, scale: 0, null: false
      t.decimal :validationstate
    end
    execute "ALTER TABLE sal.sample_classification ADD PRIMARY KEY (class_id)"

    create_table "sal.sample_types", id: false do |t|
      t.decimal :type_id, precision: 38, scale: 0, null: false
      t.string :code, limit: 240, null: false
      t.string :description, limit: 240, null: false
      t.decimal :chargable, null: false
    end
    execute "ALTER TABLE sal.sample_types ADD PRIMARY KEY (type_id)"

    create_table "sal.extraction_techniques", id: false do |t|
      t.decimal :extraction_id, precision: 38, scale: 0, null: false
      t.string :full_name, limit: 240, null: false
      t.string :short_name, limit: 6, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.string :who_created, limit: 240, null: false
      t.datetime :when_created, precision: 0, null: false
      t.decimal :to_matrix, precision: 38, scale: 0
      t.string :extraction_comment, limit: 240
      t.string :dataloadname, limit: 10
    end
    execute "ALTER TABLE sal.extraction_techniques ADD PRIMARY KEY (extraction_id)"

    create_table "sal.test_on_sample_type", id: false do |t|
      t.decimal :type_id, null: false
      t.string :type_name, limit: 240, null: false
    end
    execute "ALTER TABLE sal.test_on_sample_type ADD PRIMARY KEY (type_id)"

    create_table "sal.receipts", id: false do |t|
      t.decimal :recieve_id, precision: 38, scale: 0, null: false
      t.string :received_by, limit: 240, null: false
      t.datetime :date_received, precision: 0, null: false
      t.decimal :number_of_items, precision: 38, scale: 0, null: false
      t.string :description_of_items, limit: 240, null: false
      t.string :carrier, limit: 240
      t.string :carrier_reference, limit: 240
      t.decimal :class_of_item, precision: 38, scale: 0, null: false
      t.string :sender, limit: 240
      t.string :sender_reference, limit: 240
      t.string :attention_of_user, limit: 240
      t.string :purchase_order_reference, limit: 240
      t.decimal :job_job_id, precision: 38, scale: 0
      t.decimal :need_quote, precision: 38, scale: 0, null: false
      t.string :reason, limit: 2000
      t.decimal :cntct_contact_id, precision: 38, scale: 0
      t.decimal :used_up, precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.receipts ADD PRIMARY KEY (recieve_id)"

    create_table "sal.receipts_to_jobs", id: false do |t|
      t.decimal :receipt_to_job_id, precision: 38, scale: 0, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.string :whoattached, limit: 240, null: false
      t.datetime :whenattached, precision: 0, null: false
      t.decimal :job_job_id, precision: 38, scale: 0, null: false
      t.decimal :receive_recieve_id, precision: 38, scale: 0, null: false
      t.decimal :cntct_contact_id, precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.receipts_to_jobs ADD PRIMARY KEY (receipt_to_job_id)"

    create_table "sal.sampleattribute", id: false do |t|
      t.decimal :sampleattribute_id, null: false
      t.decimal :barcodefield_barcodefield_id, null: false
      t.string :value, limit: 140
      t.decimal :expired, null: false
      t.decimal :sample_sample_id, null: false
      t.datetime :whencreated, precision: 0
      t.string :whocreated, limit: 12
      t.string :explanation, limit: 50
      t.decimal :locked, null: false
    end
    execute "ALTER TABLE sal.sampleattribute ADD PRIMARY KEY (sampleattribute_id)"

    add_foreign_key "sal.extraction_techniques", "sal.trivial_matrix", column: :to_matrix, primary_key: :trivial_id, name: "extraction_trivialmat_fk"
    add_foreign_key "sal.samples", "sal.sample_classification", column: :client_class, primary_key: :class_id, name: "sample_sampleclas_fk", validate: false
    add_foreign_key "sal.samples", "sal.sample_classification", column: :our_class, primary_key: :class_id, name: "sample_sampleclas_fk2", validate: false
    add_foreign_key "sal.samples", "sal.sample_types", column: :sampletype_type_id, primary_key: :type_id, name: "sample_sampletype_fk", validate: false
    add_foreign_key "sal.samples", "sal.extraction_techniques", column: :extraction_extraction_id, primary_key: :extraction_id, name: "sample_extraction_fk", validate: false
    add_foreign_key "sal.tests_on_samples", "sal.test_on_sample_type", column: :type_type_id, primary_key: :type_id, name: "sys_c0078621", validate: false
    add_foreign_key "sal.receipts_to_jobs", "sal.jobs", column: :job_job_id, primary_key: :job_id, name: "receiptjob_job_fk"
    add_foreign_key "sal.receipts_to_jobs", "sal.receipts", column: :receive_recieve_id, primary_key: :recieve_id, name: "receiptjob_receive_fk"
    add_foreign_key "sal.sampleattribute", "sal.samples", column: :sample_sample_id, primary_key: :sample_id, name: "sys_c0027959"
    add_foreign_key "sal.sampleattribute", "sal.barcodefield", column: :barcodefield_barcodefield_id, primary_key: :barcodefield_id, name: "sys_c0027960"
    add_index "sal.receipts_to_jobs", :job_job_id, name: "archive_receipts_to_jobs_job"
    add_index "sal.sampleattribute", :sample_sample_id, name: "archive_sampleattribute_sample"

    if Rails.env.development?
      execute "GRANT SELECT ON sal.barcodefield, sal.sample_classification, sal.sample_types, sal.extraction_techniques, sal.test_on_sample_type, sal.receipts, sal.receipts_to_jobs, sal.sampleattribute TO sgs_quote_pilot_reader"
    end
  end

  def down
    remove_foreign_key "sal.tests_on_samples", name: "sys_c0078621"
    remove_foreign_key "sal.samples", name: "sample_extraction_fk"
    remove_foreign_key "sal.samples", name: "sample_sampletype_fk"
    remove_foreign_key "sal.samples", name: "sample_sampleclas_fk2"
    remove_foreign_key "sal.samples", name: "sample_sampleclas_fk"
    drop_table "sal.sampleattribute"
    drop_table "sal.receipts_to_jobs"
    drop_table "sal.receipts"
    drop_table "sal.test_on_sample_type"
    drop_table "sal.extraction_techniques"
    drop_table "sal.sample_types"
    drop_table "sal.sample_classification"
    drop_table "sal.barcodefield"
  end
end
