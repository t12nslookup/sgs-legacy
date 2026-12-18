class CreateSalJobTables < ActiveRecord::Migration[8.1]
  def up
    create_table "sal.jobs", id: false do |t|
      t.decimal :job_job_id, precision: 38, scale: 0
      t.decimal :quote_quote_id, precision: 38, scale: 0, null: false
      t.decimal :job_id, precision: 38, scale: 0, null: false
      t.decimal :invoice_to, precision: 38, scale: 0
      t.decimal :report_to, precision: 38, scale: 0
      t.decimal :dispatch_report_to, precision: 38, scale: 0
      t.decimal :dispatch_invoice_to, precision: 38, scale: 0
      t.decimal :priority
      t.decimal :current_issue
      t.decimal :salesman_id, precision: 38, scale: 0
      t.decimal :duration_offset
    end
    execute "ALTER TABLE sal.jobs ADD PRIMARY KEY (job_id)"
    add_index "sal.jobs", :job_job_id, unique: true, name: "job_job_uk"

    create_table "sal.jobissue", id: false do |t|
      t.decimal :jobissue_id, precision: 38, scale: 0, null: false
      t.decimal :com_branch_id, precision: 38, scale: 0, null: false
      t.datetime :date_logged_in, precision: 0, null: false
      t.string :logged_in_by, limit: 240, null: false
      t.string :inspected_by, limit: 240, null: false
      t.decimal :invoiced, precision: 38, scale: 0
      t.decimal :issue_number, null: false
      t.decimal :number_of_samples_expected, null: false
      t.string :customer_purchase_order, limit: 240
      t.string :customer_reference, limit: 240
      t.string :notes, limit: 1000
      t.string :project_site, limit: 240
      t.string :reason_for_modifications, limit: 240
      t.datetime :report_due, precision: 0, null: false
      t.decimal :turn_around_time
      t.decimal :job_job_id, precision: 38, scale: 0, null: false
      t.decimal :current_state, precision: 38, scale: 0
      t.decimal :invoiced_value
      t.decimal :invoiced_premium
      t.decimal :expected_value
      t.decimal :expected_premium
      t.decimal :cntct_contact_id, precision: 38, scale: 0
      t.decimal :jsn_state_id, precision: 38, scale: 0
      t.datetime :analysis_due, precision: 0
      t.string :project_id, limit: 240
    end
    execute "ALTER TABLE sal.jobissue ADD PRIMARY KEY (jobissue_id)"

    create_table "sal.samples", id: false do |t|
      t.decimal :sample_id, precision: 38, scale: 0, null: false
      t.decimal :storage, precision: 38, scale: 0, null: false
      t.string :customer_ref, limit: 240
      t.string :condition_of_sample, limit: 240
      t.decimal :on_hold, precision: 38, scale: 0, null: false
      t.decimal :combined_sample, precision: 38, scale: 0
      t.decimal :sample_sample_id, precision: 38, scale: 0
      t.decimal :suite_suite_id, precision: 38, scale: 0
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :sample_number, null: false
      t.string :actioner, limit: 240
      t.datetime :when_created, precision: 0
      t.string :testnname_string, limit: 2000
      t.string :storage_x, limit: 4
      t.decimal :storage_y, precision: 5, scale: 0
      t.string :customer_depth, limit: 240
      t.string :customer_location, limit: 240
      t.decimal :trivialmat_trivial_id, precision: 38, scale: 0, null: false
      t.decimal :leachate_parent, precision: 38, scale: 0
      t.decimal :extraction_extraction_id, precision: 38, scale: 0
      t.string :northing, limit: 240
      t.datetime :sampled_date, precision: 0
      t.string :sampler, limit: 240
      t.string :easting, limit: 240
      t.decimal :client_class, precision: 38, scale: 0
      t.decimal :our_class, precision: 38, scale: 0
      t.decimal :wind_wind_id, precision: 38, scale: 0
      t.decimal :outlook_outlook_id, precision: 38, scale: 0
      t.decimal :sampletype_type_id, precision: 38, scale: 0
      t.string :elevation, limit: 240
      t.decimal :sample_view_id, precision: 38, scale: 0
      t.string :dawn_api_flag, limit: 1
    end
    execute "ALTER TABLE sal.samples ADD PRIMARY KEY (sample_id)"

    create_table "sal.sample_issue", id: false do |t|
      t.decimal :sample_issue_id, precision: 38, scale: 0, null: false
      t.decimal :sample_sample_id, precision: 38, scale: 0, null: false
      t.decimal :jobissue_jobissue_id, precision: 38, scale: 0, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :subcontrct_subcontract_id, precision: 38, scale: 0
      t.datetime :expired_date, precision: 0
    end
    execute "ALTER TABLE sal.sample_issue ADD PRIMARY KEY (sample_issue_id)"

    create_table "sal.tests_on_samples", id: false do |t|
      t.decimal :sample_sample_id, precision: 38, scale: 0
      t.decimal :test_on_sample_id, precision: 38, scale: 0, null: false
      t.decimal :expired, precision: 38, scale: 0, null: false
      t.decimal :quoteitem_item_id, precision: 38, scale: 0, null: false
      t.decimal :product_product_id
      t.decimal :type_type_id
    end
    execute "ALTER TABLE sal.tests_on_samples ADD PRIMARY KEY (test_on_sample_id)"

    add_foreign_key "sal.jobs", "sal.quotes", column: :quote_quote_id, primary_key: :quote_id, name: "job_quote_fk"
    add_foreign_key "sal.jobs", "sal.jobissue", column: :current_issue, primary_key: :jobissue_id, name: "sys_c0027535", deferrable: :deferred
    add_foreign_key "sal.jobissue", "sal.jobs", column: :job_job_id, primary_key: :job_id, name: "jobissue_job_fk"
    add_foreign_key "sal.samples", "sal.trivial_matrix", column: :trivialmat_trivial_id, primary_key: :trivial_id, name: "sample_trivialmat_fk"
    add_foreign_key "sal.samples", "sal.samples", column: :sample_sample_id, primary_key: :sample_id, name: "sample_sample_fk"
    add_foreign_key "sal.samples", "sal.samples", column: :leachate_parent, primary_key: :sample_id, name: "sample_sample_fk2"
    add_foreign_key "sal.samples", "sal.samples", column: :sample_view_id, primary_key: :sample_id, name: "sys_c0051987"
    add_foreign_key "sal.sample_issue", "sal.jobissue", column: :jobissue_jobissue_id, primary_key: :jobissue_id, name: "sampissue_jobissue_fk"
    add_foreign_key "sal.sample_issue", "sal.samples", column: :sample_sample_id, primary_key: :sample_id, name: "sampissue_sample_fk"
    add_foreign_key "sal.tests_on_samples", "sal.samples", column: :sample_sample_id, primary_key: :sample_id, name: "test4samp_sample_fk"
    add_foreign_key "sal.tests_on_samples", "sal.quote_items", column: :quoteitem_item_id, primary_key: :item_id, name: "test4samp_quoteitem_fk"
    add_index "sal.jobissue", :job_job_id, name: "archive_jobissue_job"
    add_index "sal.sample_issue", :jobissue_jobissue_id, name: "archive_sample_issue_jobissue"
    add_index "sal.sample_issue", :sample_sample_id, name: "archive_sample_issue_sample"
    add_index "sal.tests_on_samples", :sample_sample_id, name: "archive_tests_on_samples_sample"

    if Rails.env.development?
      execute "GRANT SELECT ON sal.jobs, sal.jobissue, sal.samples, sal.sample_issue, sal.tests_on_samples TO sgs_quote_pilot_reader"
    end
  end

  def down
    remove_foreign_key "sal.jobs", name: "sys_c0027535"
    drop_table "sal.tests_on_samples"
    drop_table "sal.sample_issue"
    drop_table "sal.samples"
    drop_table "sal.jobissue"
    drop_table "sal.jobs"
  end
end
