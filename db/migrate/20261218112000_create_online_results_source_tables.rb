class CreateOnlineResultsSourceTables < ActiveRecord::Migration[8.1]
  def up
    create_schema :sal_client
    create_table "sal.companies", id: false do |t|
      t.decimal "company_id", precision: 38, scale: 0, null: false
      t.string "name", limit: 240, null: false
      t.string "customer_number", limit: 240
      t.decimal "expired", precision: 38, scale: 0, null: false
      t.string "createdby", limit: 240, null: false
      t.string "phoneticname", limit: 240
      t.string "acronym_name", limit: 240
      t.decimal "default_invoice_to", precision: 38, scale: 0
      t.decimal "default_report_to", precision: 38, scale: 0
      t.string "logo_url", limit: 30
      t.string "short_name", limit: 50
      t.decimal "showcostonreview", precision: 38, scale: 0
      t.decimal "waive_minimum_charge", precision: 38, scale: 0
      t.decimal "waive_disposal_charge", precision: 38, scale: 0
      t.decimal "dont_email_invoices", precision: 38, scale: 0, null: false
      t.decimal "purchase_order_required", precision: 38, scale: 0
      t.decimal "general_state_state_id", precision: 38, scale: 0
      t.datetime "datecreated", precision: 0
      t.decimal "minimum_invoice"
      t.decimal "minimum_sample"
      t.decimal "priority", precision: 38, scale: 0
      t.decimal "payment_required", precision: 38, scale: 0
      t.string "exchequer_location", limit: 10
      t.decimal "customer_category_id", precision: 38, scale: 0
      t.datetime "credit_review_date", precision: 0, null: false
      t.decimal "credit_check_status_id", precision: 8, scale: 0, null: false
    end
    execute "ALTER TABLE sal.companies ADD PRIMARY KEY (\"company_id\")"

    create_table "sal.company_branches", id: false do |t|
      t.decimal "branch_id", precision: 38, scale: 0, null: false
      t.string "name", limit: 240
      t.string "address", limit: 240, null: false
      t.string "postcode", limit: 240
      t.string "phone", limit: 240, null: false
      t.string "fax", limit: 240
      t.string "branch_email", limit: 240
      t.decimal "default___discount"
      t.decimal "expired", precision: 38, scale: 0, null: false
      t.decimal "cmpny_company_id", precision: 38, scale: 0, null: false
      t.decimal "currency_currency_id", precision: 38, scale: 0
      t.decimal "supplier_state", precision: 38, scale: 0
      t.decimal "customer_state", precision: 38, scale: 0
      t.string "supplier_account", limit: 240
      t.string "createdby", limit: 240, null: false
      t.decimal "default_invoice_to", precision: 38, scale: 0
      t.decimal "default_report_to", precision: 38, scale: 0
      t.decimal "branch_view_id", precision: 38, scale: 0
      t.string "tacac", limit: 240
      t.decimal "default_vat_rate"
      t.decimal "general_state_state_id", precision: 38, scale: 0
      t.datetime "online_invoice_start_date", precision: 0
      t.datetime "datecreated", precision: 0
      t.datetime "new_date", precision: 0
      t.datetime "last_job_date", precision: 0
      t.string "exchequer_code", limit: 50
      t.string "exchequer_vat_code", limit: 3
      t.string "vat_text", limit: 300
    end
    execute "ALTER TABLE sal.company_branches ADD PRIMARY KEY (\"branch_id\")"

    create_table "sal.contacts", id: false do |t|
      t.decimal "contact_id", precision: 38, scale: 0, null: false
      t.string "email", limit: 240
      t.string "fax", limit: 240
      t.string "phone", limit: 240
      t.string "role", limit: 240
      t.decimal "expired", precision: 38, scale: 0, null: false
      t.decimal "com_branch_id", precision: 38, scale: 0, null: false
      t.decimal "person_person_id", precision: 38, scale: 0, null: false
      t.string "mobile", limit: 240
      t.string "createdby", limit: 240, null: false
      t.datetime "datecreated", precision: 0
      t.decimal "default_report_to", precision: 38, scale: 0
      t.decimal "default_invoice_to", precision: 38, scale: 0
      t.string "extension", limit: 240
      t.decimal "general_state_state_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.contacts ADD PRIMARY KEY (\"contact_id\")"

    create_table "sal.test_type", id: false do |t|
      t.decimal "test_type_id", precision: 38, scale: 0, null: false
      t.string "test_type_name", limit: 240, null: false
      t.decimal "expired", precision: 38, scale: 0, null: false
      t.string "whocreated", limit: 240, null: false
      t.datetime "whencreated", precision: 0, null: false
    end
    execute "ALTER TABLE sal.test_type ADD PRIMARY KEY (\"test_type_id\")"

    create_table "sal.aliquots", id: false do |t|
      t.decimal "aliquiot_id", precision: 38, scale: 0, null: false
      t.string "name", limit: 240, null: false
      t.decimal "sample_sample_id", precision: 38, scale: 0, null: false
      t.decimal "subcontrct_subcontract_id", precision: 38, scale: 0
      t.decimal "extraction_extraction_id", precision: 38, scale: 0, null: false
      t.decimal "initial_quantity", null: false
      t.decimal "initial_units", precision: 38, scale: 0, null: false
      t.decimal "equipment_equipment_id", precision: 38, scale: 0
      t.decimal "final_quantity"
      t.decimal "final_units", precision: 38, scale: 0
      t.datetime "aliquot_date", precision: 0, null: false
      t.string "actioner", limit: 240, null: false
      t.decimal "aliquot_sort", precision: 38, scale: 0
      t.decimal "extraction_result_basis", precision: 38, scale: 0
      t.decimal "regulatory_trivial_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.aliquots ADD PRIMARY KEY (\"aliquiot_id\")"

    create_table "sal.tests_on_aliquot", id: false do |t|
      t.decimal "test_on_sample_id", precision: 38, scale: 0, null: false
      t.decimal "test_part_of_suite", precision: 38, scale: 0
      t.decimal "extract_aliquiot_id", precision: 38, scale: 0, null: false
      t.decimal "testnname_test_and_name_id", precision: 38, scale: 0, null: false
      t.decimal "suite_suite_id", precision: 38, scale: 0
      t.decimal "show", precision: 38, scale: 0
      t.decimal "price", null: false
      t.decimal "expired", precision: 38, scale: 0
      t.decimal "current_state", precision: 38, scale: 0
      t.decimal "omit", precision: 38, scale: 0
      t.decimal "state_name_local", precision: 38, scale: 0
      t.decimal "product_product_id", precision: 38, scale: 0
      t.decimal "test_on_aliquot_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.tests_on_aliquot ADD PRIMARY KEY (\"test_on_sample_id\")"

    create_table "sal.testresults", id: false do |t|
      t.decimal "test_result_id", precision: 38, scale: 0, null: false
      t.datetime "date_of_test", precision: 0, null: false
      t.string "analyst", limit: 240, null: false
      t.decimal "result_type", precision: 38, scale: 0
      t.decimal "result_value"
      t.decimal "result_top_units", precision: 38, scale: 0
      t.decimal "result_bottom_units", precision: 38, scale: 0
      t.decimal "state_of_result", precision: 38, scale: 0, null: false
      t.decimal "extractest_test_on_sample_id", precision: 38, scale: 0
      t.decimal "equipment_equipment_id", precision: 38, scale: 0
      t.decimal "not_detected", precision: 38, scale: 0
      t.decimal "no_result_obtained", precision: 38, scale: 0
      t.decimal "testname_testname_id", precision: 38, scale: 0
      t.decimal "reported_lod"
      t.decimal "recovery"
      t.decimal "uncertainty"
      t.decimal "sampling_recovery"
      t.decimal "upload_result_id", precision: 38, scale: 0
      t.decimal "qc_result_id", precision: 38, scale: 0
      t.decimal "accreditation_id", precision: 38, scale: 0
      t.string "ashby_api_result", limit: 1
    end
    execute "ALTER TABLE sal.testresults ADD PRIMARY KEY (\"test_result_id\")"

    create_table "sal.caveat", id: false do |t|
      t.decimal "caveat_id", precision: 38, scale: 0, null: false
      t.string "description", limit: 500, null: false
      t.decimal "expired", precision: 38, scale: 0, null: false
      t.string "createdby", limit: 30, null: false
      t.datetime "whencreated", precision: 0, null: false
      t.string "short_description", limit: 100, null: false
    end
    execute "ALTER TABLE sal.caveat ADD PRIMARY KEY (\"caveat_id\")"

    create_table "sal.caveattoresult", id: false do |t|
      t.decimal "caveattoresult_id", precision: 38, scale: 0, null: false
      t.decimal "testresult_testresult_id", precision: 38, scale: 0, null: false
      t.decimal "caveat_caveat_id", precision: 38, scale: 0, null: false
      t.decimal "expired", precision: 38, scale: 0, null: false
      t.string "createdby", limit: 30
      t.datetime "whencreated", precision: 0, null: false
    end
    execute "ALTER TABLE sal.caveattoresult ADD PRIMARY KEY (\"caveattoresult_id\")"

    create_table "sal.report", id: false do |t|
      t.decimal "report_id", precision: 38, scale: 0, null: false
      t.string "who", limit: 25, null: false
      t.datetime "whencreated", precision: 0, null: false
      t.decimal "jobissue_jobissue_id", precision: 38, scale: 0
      t.decimal "jsn_state_id", precision: 38, scale: 0
      t.decimal "reporttype_reporttype_id", precision: 38, scale: 0
      t.string "reportnote", limit: 255
      t.decimal "reportissue", precision: 38, scale: 0
      t.decimal "version", precision: 38, scale: 0
      t.string "title_prefix", limit: 100
      t.string "title_postfix", limit: 100
      t.decimal "dawn_api_flag", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal.report ADD PRIMARY KEY (\"report_id\")"

    create_table "sal_client.product_names", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.string "name", limit: 255
      t.decimal "quote_id", precision: 38, scale: 0
      t.decimal "company_id", precision: 38, scale: 0
      t.decimal "expired", precision: 38, scale: 0
      t.decimal "default_test_schedule_id", precision: 38, scale: 0
      t.datetime "last_registered_at", precision: 0
      t.decimal "sample_attributes_template", precision: 38, scale: 0
      t.datetime "updated_at", precision: 0
    end
    execute "ALTER TABLE sal_client.product_names ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.products", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.string "name", limit: 255
      t.decimal "product_name_id", precision: 38, scale: 0
      t.decimal "expired", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
      t.decimal "trigger_set_id", precision: 38, scale: 0
      t.decimal "time_delay", precision: 38, scale: 0
      t.string "short_name", limit: 255
      t.decimal "company_id", precision: 38, scale: 0
      t.decimal "quote_id", precision: 38, scale: 0
      t.decimal "matrix_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal_client.products ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.product_barcodefield_types", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.string "name", limit: 255
      t.decimal "expired", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
    end
    execute "ALTER TABLE sal_client.product_barcodefield_types ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.product_barcodefields", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.decimal "product_name_id", precision: 38, scale: 0
      t.decimal "barcode_field_id", precision: 38, scale: 0
      t.decimal "expired", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
      t.string "default_value", limit: 255
      t.decimal "required", precision: 38, scale: 0
      t.decimal "clear_for_new_sample", precision: 38, scale: 0
      t.decimal "product_barcodefield_type_id", precision: 38, scale: 0
      t.decimal "sample_attribute_group_id", precision: 38, scale: 0
      t.decimal "default_attribute_option_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal_client.product_barcodefields ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.attribute_options", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.string "name", limit: 255
      t.decimal "product_barcodefield_id", precision: 38, scale: 0
      t.decimal "expired", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
    end
    execute "ALTER TABLE sal_client.attribute_options ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.test_schedules", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.string "name", limit: 255
      t.decimal "product_name_id", precision: 38, scale: 0
      t.decimal "expired", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
      t.decimal "template", precision: 38, scale: 0
      t.decimal "test_schedule_type_id", precision: 38, scale: 0
      t.decimal "company_id", precision: 38, scale: 0
      t.decimal "sample_attribute_group_id", precision: 38, scale: 0
      t.decimal "only_action_id", precision: 38, scale: 0
      t.decimal "trivial_matrix_id", precision: 38, scale: 0
      t.decimal "updated_test_schedule_id", precision: 38, scale: 0
      t.decimal "can_pick_tests", precision: 38, scale: 0
      t.decimal "default_trivial_override", precision: 38, scale: 0
      t.decimal "previous_test_schedule_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal_client.test_schedules ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.trigger_sets", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.decimal "company_id", precision: 38, scale: 0
      t.string "name", limit: 255
      t.decimal "expired", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
      t.string "colour", limit: 255
      t.decimal "trigger_set_type_id", precision: 38, scale: 0
      t.decimal "default_dilution_product_id", precision: 38, scale: 0
      t.decimal "previous_trigger_set_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal_client.trigger_sets ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.trigger_values", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.decimal "trigger_set_id", precision: 38, scale: 0
      t.decimal "testname_id", precision: 38, scale: 0
      t.decimal "matrix_id", precision: 38, scale: 0
      t.decimal "min"
      t.decimal "max"
      t.decimal "expired", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
      t.decimal "top_unit_id", precision: 38, scale: 0
      t.decimal "bottom_unit_id", precision: 38, scale: 0
      t.decimal "warning"
      t.string "username", limit: 255
    end
    execute "ALTER TABLE sal_client.trigger_values ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.registered_samples", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.string "name", limit: 255
      t.decimal "printed", precision: 1, scale: 0
      t.decimal "receipt_id", precision: 38, scale: 0
      t.decimal "product_id", precision: 38, scale: 0
      t.decimal "test_schedule_id", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
      t.decimal "sample_id", precision: 38, scale: 0
      t.decimal "Job_id", precision: 38, scale: 0
      t.decimal "contact_id", precision: 38, scale: 0
      t.decimal "quote_id", precision: 38, scale: 0
      t.datetime "date_of_test", precision: 0
      t.datetime "expired_at", precision: 0
      t.decimal "price"
      t.datetime "date_of_production", precision: 0
      t.decimal "retest_id", precision: 38, scale: 0
      t.decimal "testing_type_id", precision: 38, scale: 0
      t.decimal "trigger_set_id", precision: 38, scale: 0
      t.decimal "product_test_schedule_id", precision: 38, scale: 0
      t.decimal "registered_sample_study_id", precision: 38, scale: 0
      t.decimal "trivial_matrix_id", precision: 38, scale: 0
      t.decimal "product_name_id", precision: 38, scale: 0
      t.decimal "current_location_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal_client.registered_samples ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.registered_sample_attributes", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.string "value", limit: 255
      t.decimal "registered_sample_id", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
      t.decimal "attribute_option_id", precision: 38, scale: 0
      t.decimal "product_barcodefield_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal_client.registered_sample_attributes ADD PRIMARY KEY (\"id\")"

    create_table "sal_client.registered_sample_tests", id: false do |t|
      t.decimal "id", precision: 38, scale: 0, null: false
      t.decimal "registered_sample_id", precision: 38, scale: 0
      t.decimal "expired", precision: 38, scale: 0
      t.decimal "test_and_name_id", precision: 38, scale: 0
      t.datetime "created_at", precision: 0
      t.datetime "updated_at", precision: 0
      t.decimal "price"
      t.decimal "quote_item_id", precision: 38, scale: 0
    end
    execute "ALTER TABLE sal_client.registered_sample_tests ADD PRIMARY KEY (\"id\")"

    create_table "public.result_search_imports", primary_key: :job_id,
                 id: { type: :decimal, precision: 38, scale: 0 } do |t|
      t.datetime :extracted_at, null: false
    end

    add_foreign_key "sal.company_branches", "sal.companies", column: :cmpny_company_id, primary_key: :company_id
    add_foreign_key "sal.contacts", "sal.company_branches", column: :com_branch_id, primary_key: :branch_id
    add_foreign_key "sal.aliquots", "sal.samples", column: :sample_sample_id, primary_key: :sample_id
    add_foreign_key "sal.aliquots", "sal.extraction_techniques", column: :extraction_extraction_id, primary_key: :extraction_id
    add_foreign_key "sal.tests_on_aliquot", "sal.aliquots", column: :extract_aliquiot_id, primary_key: :aliquiot_id
    add_foreign_key "sal.tests_on_aliquot", "sal.tests_and_names", column: :testnname_test_and_name_id, primary_key: :test_and_name_id
    add_foreign_key "sal.testresults", "sal.tests_on_aliquot", column: :extractest_test_on_sample_id, primary_key: :test_on_sample_id
    add_foreign_key "sal.testresults", "sal.testnames", column: :testname_testname_id, primary_key: :testname_id
    add_foreign_key "sal.caveattoresult", "sal.testresults", column: :testresult_testresult_id, primary_key: :test_result_id
    add_foreign_key "sal.caveattoresult", "sal.caveat", column: :caveat_caveat_id, primary_key: :caveat_id
    add_foreign_key "sal.report", "sal.jobissue", column: :jobissue_jobissue_id, primary_key: :jobissue_id
    add_foreign_key "sal_client.registered_sample_attributes", "sal_client.registered_samples", column: :registered_sample_id
    add_foreign_key "sal_client.registered_sample_attributes", "sal_client.product_barcodefields", column: :product_barcodefield_id
    add_foreign_key "sal_client.registered_sample_attributes", "sal_client.attribute_options", column: :attribute_option_id
    add_foreign_key "sal_client.registered_sample_tests", "sal_client.registered_samples", column: :registered_sample_id
    add_foreign_key "sal_client.registered_samples", "sal.contacts", column: :contact_id, primary_key: :contact_id
    add_foreign_key "sal_client.registered_samples", "sal.samples", column: :sample_id, primary_key: :sample_id
    add_foreign_key "sal_client.registered_samples", "sal.receipts", column: :receipt_id, primary_key: :recieve_id
    add_foreign_key "sal_client.registered_samples", "sal_client.product_names", column: :product_name_id
    add_foreign_key "sal_client.registered_samples", "sal_client.products", column: :product_id
    add_foreign_key "sal_client.registered_samples", "sal_client.test_schedules", column: :test_schedule_id
    add_foreign_key "sal_client.registered_samples", "sal_client.trigger_sets", column: :trigger_set_id
    add_foreign_key "sal_client.trigger_values", "sal_client.trigger_sets", column: :trigger_set_id
    add_foreign_key "sal_client.product_barcodefields", "sal.barcodefield", column: :barcode_field_id, primary_key: :barcodefield_id
    add_foreign_key "sal_client.product_barcodefields", "sal_client.product_barcodefield_types", column: :product_barcodefield_type_id

    add_index "sal.company_branches", :cmpny_company_id, name: "archive_results_branch_company"
    add_index "sal.contacts", :com_branch_id, name: "archive_results_contact_branch"
    add_index "sal.aliquots", :sample_sample_id, name: "archive_aliquots_sample"
    add_index "sal.tests_on_aliquot", :extract_aliquiot_id, name: "archive_testaliquot_aliquot"
    add_index "sal.testresults", :extractest_test_on_sample_id, name: "archive_results_testaliquot"
    add_index "sal.caveattoresult", :testresult_testresult_id, name: "archive_result_caveats_result"
    add_index "sal.report", :jobissue_jobissue_id, name: "archive_reports_jobissue"
    add_index "sal_client.registered_samples", :contact_id, name: "archive_registered_contact"
    add_index "sal_client.registered_samples", :sample_id, name: "archive_registered_sample"
    add_index "sal_client.registered_samples", "Job_id", name: "archive_registered_job"
    add_index "sal_client.registered_samples", :created_at, name: "archive_registered_created"
    add_index "sal_client.registered_samples", :date_of_test, name: "archive_registered_test_date"
    add_index "sal_client.registered_sample_attributes", :registered_sample_id, name: "archive_registered_attributes"
    add_index "sal_client.registered_sample_tests", :registered_sample_id, name: "archive_registered_tests"
    add_index "sal_client.trigger_values", [ :trigger_set_id, :testname_id, :matrix_id ], name: "archive_trigger_lookup"

    if Rails.env.development?
      execute "GRANT USAGE ON SCHEMA sal_client TO sgs_quote_pilot_reader"
      execute "GRANT SELECT ON ALL TABLES IN SCHEMA sal_client TO sgs_quote_pilot_reader"
      execute "GRANT SELECT ON sal.companies, sal.company_branches, sal.contacts, sal.test_type, sal.aliquots, sal.tests_on_aliquot, sal.testresults, sal.caveat, sal.caveattoresult, sal.report TO sgs_quote_pilot_reader"
      execute "GRANT SELECT ON public.result_search_imports TO sgs_quote_pilot_reader"
    end
  end

  def down
    drop_table "public.result_search_imports"
    drop_table "sal_client.registered_sample_tests"
    drop_table "sal_client.registered_sample_attributes"
    drop_table "sal_client.registered_samples"
    drop_table "sal_client.trigger_values"
    drop_table "sal_client.trigger_sets"
    drop_table "sal_client.test_schedules"
    drop_table "sal_client.attribute_options"
    drop_table "sal_client.product_barcodefields"
    drop_table "sal_client.product_barcodefield_types"
    drop_table "sal_client.products"
    drop_table "sal_client.product_names"
    drop_table "sal.report"
    drop_table "sal.caveattoresult"
    drop_table "sal.caveat"
    drop_table "sal.testresults"
    drop_table "sal.tests_on_aliquot"
    drop_table "sal.aliquots"
    drop_table "sal.test_type"
    drop_table "sal.contacts"
    drop_table "sal.company_branches"
    drop_table "sal.companies"
    drop_schema :sal_client
  end
end
