# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_19_100000) do
  create_schema "sal"
  create_schema "sal_client"

  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "public.archive_customers", primary_key: "company_id", force: :cascade do |t|
    t.string "name", null: false
  end

  create_table "public.customer_trigger_imports", primary_key: "company_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.datetime "extracted_at", null: false
  end

  create_table "public.invoice_snapshot_items", force: :cascade do |t|
    t.bigint "invoice_snapshot_id", null: false
    t.decimal "quantity"
    t.decimal "value"
    t.string "description"
    t.string "matrix_name"
    t.string "technique"
    t.index ["invoice_snapshot_id"], name: "index_invoice_snapshot_items_on_invoice_snapshot_id"
  end

  create_table "public.invoice_snapshot_jobs", force: :cascade do |t|
    t.bigint "invoice_snapshot_id", null: false
    t.bigint "jobissue_id", null: false
    t.bigint "job_id", null: false
    t.integer "issue_number"
    t.index ["invoice_snapshot_id"], name: "index_invoice_snapshot_jobs_on_invoice_snapshot_id"
  end

  create_table "public.invoice_snapshots", force: :cascade do |t|
    t.string "invoice_number"
    t.string "invoice_prefix"
    t.string "invoice_postfix"
    t.integer "invoice_type"
    t.datetime "when_invoiced"
    t.decimal "invoiced_value"
    t.decimal "invoiced_premium"
    t.decimal "vat_rate"
    t.decimal "minimum_charge"
    t.string "currency_string"
    t.string "client_company"
    t.string "client_contact"
    t.datetime "extracted_at", null: false
    t.bigint "customer_id"
    t.bigint "customer_branch_id"
    t.index ["customer_id"], name: "index_invoice_snapshots_on_customer_id"
  end

  create_table "public.job_analysis_components", force: :cascade do |t|
    t.bigint "job_snapshot_id", null: false
    t.bigint "quote_item_id", null: false
    t.bigint "component_quote_item_id"
    t.string "analysis"
    t.string "technique"
    t.string "accreditation"
    t.bigint "test_definition_id"
    t.bigint "test_and_name_id"
    t.bigint "test_name_id"
    t.decimal "lod_override"
    t.decimal "default_lod"
    t.decimal "lod"
    t.bigint "units_top_override_id"
    t.bigint "units_top_default_id"
    t.bigint "units_bottom_override_id"
    t.bigint "units_bottom_default_id"
    t.bigint "units_top_id"
    t.bigint "units_bottom_id"
    t.string "units_top_name"
    t.string "units_bottom_name"
    t.integer "significant_figures"
    t.integer "maximum_decimal_places"
    t.bigint "accreditation_id"
    t.string "accreditation_reportcode"
    t.index ["job_snapshot_id"], name: "index_job_analysis_components_on_job_snapshot_id"
  end

  create_table "public.job_sample_tests", force: :cascade do |t|
    t.bigint "job_sample_id", null: false
    t.bigint "source_test_id", null: false
    t.bigint "quote_item_id"
    t.string "analysis"
    t.string "technique"
    t.string "matrix_name"
    t.bigint "suite_id"
    t.boolean "group_placeholder", default: false, null: false
    t.bigint "test_definition_id"
    t.bigint "test_and_name_id"
    t.bigint "test_name_id"
    t.decimal "lod_override"
    t.decimal "default_lod"
    t.decimal "lod"
    t.bigint "units_top_override_id"
    t.bigint "units_top_default_id"
    t.bigint "units_bottom_override_id"
    t.bigint "units_bottom_default_id"
    t.bigint "units_top_id"
    t.bigint "units_bottom_id"
    t.string "units_top_name"
    t.string "units_bottom_name"
    t.integer "significant_figures"
    t.integer "maximum_decimal_places"
    t.bigint "accreditation_id"
    t.string "accreditation_reportcode"
    t.string "accreditation"
    t.index ["job_sample_id"], name: "index_job_sample_tests_on_job_sample_id"
  end

  create_table "public.job_samples", force: :cascade do |t|
    t.bigint "job_snapshot_id", null: false
    t.bigint "source_sample_id", null: false
    t.string "sample_number"
    t.string "customer_reference"
    t.string "matrix_name"
    t.string "condition"
    t.string "location"
    t.string "depth"
    t.integer "on_hold"
    t.index ["job_snapshot_id", "source_sample_id"], name: "index_job_samples_on_job_snapshot_id_and_source_sample_id", unique: true
    t.index ["job_snapshot_id"], name: "index_job_samples_on_job_snapshot_id"
  end

  create_table "public.job_snapshots", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.integer "issue_number"
    t.bigint "quote_id"
    t.string "client_company"
    t.string "client_contact"
    t.string "customer_reference"
    t.string "customer_purchase_order"
    t.string "project_site"
    t.text "notes"
    t.datetime "date_logged_in"
    t.datetime "analysis_due"
    t.datetime "report_due"
    t.decimal "expected_value"
    t.decimal "expected_premium"
    t.datetime "extracted_at", null: false
    t.string "currency_string"
    t.boolean "analysis_details_imported", default: false, null: false
    t.boolean "accreditation_imported", default: false, null: false
    t.bigint "customer_id"
    t.bigint "customer_branch_id"
    t.index ["customer_id"], name: "index_job_snapshots_on_customer_id"
  end

  create_table "public.micro_review_imports", primary_key: "job_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.datetime "extracted_at", null: false
  end

  create_table "public.quote_groups", force: :cascade do |t|
    t.bigint "quote_snapshot_id", null: false
    t.bigint "parent_group_id"
    t.string "matrix_name"
    t.string "group_name"
    t.text "group_comment"
    t.integer "sort_order"
    t.integer "expected_no_of_samples"
    t.integer "quote_as_group"
    t.integer "expand_inline"
    t.integer "quoteitem_count"
    t.decimal "direct_price"
    t.bigint "matrix_id"
    t.index ["quote_snapshot_id"], name: "index_quote_groups_on_quote_snapshot_id"
  end

  create_table "public.quote_items", force: :cascade do |t|
    t.bigint "quote_group_id", null: false
    t.string "analysis"
    t.string "technique"
    t.integer "position"
    t.decimal "quote_price"
    t.bigint "test_definition_id"
    t.bigint "test_and_name_id"
    t.bigint "test_name_id"
    t.decimal "lod_override"
    t.decimal "default_lod"
    t.decimal "lod"
    t.bigint "units_top_override_id"
    t.bigint "units_top_default_id"
    t.bigint "units_bottom_override_id"
    t.bigint "units_bottom_default_id"
    t.bigint "units_top_id"
    t.bigint "units_bottom_id"
    t.string "units_top_name"
    t.string "units_bottom_name"
    t.integer "significant_figures"
    t.integer "maximum_decimal_places"
    t.bigint "accreditation_id"
    t.string "accreditation_reportcode"
    t.string "accreditation"
    t.bigint "subcontract_type_id"
    t.string "subcontract_reportcode"
    t.index ["quote_group_id"], name: "index_quote_items_on_quote_group_id"
  end

  create_table "public.quote_price_breaks", force: :cascade do |t|
    t.bigint "quote_group_id", null: false
    t.decimal "break_level"
    t.decimal "rate"
    t.index ["quote_group_id"], name: "index_quote_price_breaks_on_quote_group_id"
  end

  create_table "public.quote_snapshots", force: :cascade do |t|
    t.bigint "quote_id", null: false
    t.integer "issue_number"
    t.datetime "issued_at"
    t.text "top_text"
    t.text "bottom_text"
    t.string "client_reference"
    t.string "client_company"
    t.string "client_contact"
    t.string "client_phone"
    t.string "client_fax"
    t.string "quoter_name"
    t.string "quoter_phone"
    t.string "quoter_email"
    t.datetime "extracted_at", null: false
    t.string "currency_string"
    t.integer "display_total"
    t.boolean "pricing_imported", default: false, null: false
    t.decimal "minimum_invoice"
    t.decimal "minimum_sample"
    t.boolean "analysis_details_imported", default: false, null: false
    t.boolean "accreditation_imported", default: false, null: false
    t.bigint "customer_id"
    t.bigint "customer_branch_id"
    t.bigint "source_attempt_state_id"
    t.integer "source_state_code"
    t.string "source_state_name"
    t.bigint "source_current_attempt_id"
    t.index ["customer_id"], name: "index_quote_snapshots_on_customer_id"
  end

  create_table "public.quote_turnarounds", force: :cascade do |t|
    t.bigint "quote_snapshot_id", null: false
    t.decimal "turnaround_days"
    t.decimal "surcharge"
    t.index ["quote_snapshot_id"], name: "index_quote_turnarounds_on_quote_snapshot_id"
  end

  create_table "public.result_search_imports", primary_key: "job_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.datetime "extracted_at", null: false
  end

  create_table "public.results_trends_imports", primary_key: "job_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.datetime "extracted_at", null: false
  end

  add_foreign_key "public.invoice_snapshot_items", "public.invoice_snapshots"
  add_foreign_key "public.invoice_snapshot_jobs", "public.invoice_snapshots"
  add_foreign_key "public.invoice_snapshots", "public.archive_customers", column: "customer_id", primary_key: "company_id"
  add_foreign_key "public.job_analysis_components", "public.job_snapshots"
  add_foreign_key "public.job_sample_tests", "public.job_samples"
  add_foreign_key "public.job_samples", "public.job_snapshots"
  add_foreign_key "public.job_snapshots", "public.archive_customers", column: "customer_id", primary_key: "company_id"
  add_foreign_key "public.quote_groups", "public.quote_snapshots"
  add_foreign_key "public.quote_items", "public.quote_groups"
  add_foreign_key "public.quote_price_breaks", "public.quote_groups"
  add_foreign_key "public.quote_snapshots", "public.archive_customers", column: "customer_id", primary_key: "company_id"
  add_foreign_key "public.quote_turnarounds", "public.quote_snapshots"

  create_table "sal.accreditation", primary_key: "accreditation_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "accreditation_name", limit: 240, null: false
    t.string "image_url", limit: 240
    t.decimal "expired", precision: 38, null: false
    t.string "description", limit: 240, null: false
    t.string "reportcode", limit: 10, null: false
    t.decimal "detailed_subcontracting"
  end

  create_table "sal.aliquots", primary_key: "aliquiot_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 240, null: false
    t.decimal "sample_sample_id", precision: 38, null: false
    t.decimal "subcontrct_subcontract_id", precision: 38
    t.decimal "extraction_extraction_id", precision: 38, null: false
    t.decimal "initial_quantity", null: false
    t.decimal "initial_units", precision: 38, null: false
    t.decimal "equipment_equipment_id", precision: 38
    t.decimal "final_quantity"
    t.decimal "final_units", precision: 38
    t.datetime "aliquot_date", precision: 0, null: false
    t.string "actioner", limit: 240, null: false
    t.decimal "aliquot_sort", precision: 38
    t.decimal "extraction_result_basis", precision: 38
    t.decimal "regulatory_trivial_id", precision: 38
    t.index ["sample_sample_id"], name: "archive_aliquots_sample"
  end

  create_table "sal.attempt_history", primary_key: "history_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "parent_attempt", precision: 38, null: false
    t.decimal "child_attempt", precision: 38, null: false
    t.decimal "supercedes", precision: 38, null: false
    t.index ["child_attempt"], name: "index_attempt_history_on_child_attempt"
    t.index ["parent_attempt"], name: "index_attempt_history_on_parent_attempt"
  end

  create_table "sal.attempt_labels", primary_key: "attempt_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "quote_quote_id", precision: 38, null: false
    t.decimal "issue_number", precision: 38
  end

  create_table "sal.attempt_to_correspondence", primary_key: "a2c_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "correspondence_id", precision: 38, null: false
    t.decimal "attempt_attempt_id", precision: 38, null: false
    t.datetime "expired", precision: 0
    t.index ["attempt_attempt_id"], name: "index_attempt_to_correspondence_on_attempt_attempt_id"
  end

  create_table "sal.attempts", primary_key: "attempt_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "quoter", limit: 240, null: false
    t.datetime "accessed_time", precision: 0, null: false
    t.decimal "quote_style", precision: 38
    t.decimal "quote_media", precision: 38
    t.string "top_text", limit: 1500
    t.string "bottom_text", limit: 1500
    t.decimal "current_state", precision: 38, null: false
    t.decimal "quote_quote_id", precision: 38, null: false
    t.decimal "stage1_days", precision: 38
    t.decimal "stage2_days", precision: 38
    t.decimal "stage2_percent"
    t.decimal "stage3_days", precision: 38
    t.decimal "stage3_percent"
    t.decimal "template_template_id_footer", precision: 38
    t.decimal "quote_style_version", precision: 38
    t.decimal "display_total", precision: 38
    t.string "client_reference", limit: 240
    t.decimal "append_expanded_suites", precision: 38
    t.decimal "append_method_statements", precision: 38
    t.decimal "append_full_termsi"
    t.decimal "issue_number", precision: 38
    t.decimal "cntct_contact_id"
    t.decimal "append_quote_contents"
    t.decimal "append_quote_summary"
    t.decimal "minimum_invoice"
    t.decimal "minimum_sample"
    t.decimal "incremental_quote", null: false
    t.string "append_full_terms", limit: 5
    t.index ["quote_quote_id"], name: "archive_attempts_quote"
  end

  create_table "sal.barcodefield", primary_key: "barcodefield_id", id: :decimal, force: :cascade do |t|
    t.string "name", limit: 40
    t.string "barcode", limit: 10, null: false
    t.decimal "expired", null: false
    t.decimal "editable"
    t.decimal "barcodefield_type_id"
    t.decimal "hidden"
  end

  create_table "sal.caveat", primary_key: "caveat_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "description", limit: 500, null: false
    t.decimal "expired", precision: 38, null: false
    t.string "createdby", limit: 30, null: false
    t.datetime "whencreated", precision: 0, null: false
    t.string "short_description", limit: 100, null: false
  end

  create_table "sal.caveattoresult", primary_key: "caveattoresult_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "testresult_testresult_id", precision: 38, null: false
    t.decimal "caveat_caveat_id", precision: 38, null: false
    t.decimal "expired", precision: 38, null: false
    t.string "createdby", limit: 30
    t.datetime "whencreated", precision: 0, null: false
    t.index ["testresult_testresult_id"], name: "archive_result_caveats_result"
  end

  create_table "sal.companies", primary_key: "company_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 240, null: false
    t.string "customer_number", limit: 240
    t.decimal "expired", precision: 38, null: false
    t.string "createdby", limit: 240, null: false
    t.string "phoneticname", limit: 240
    t.string "acronym_name", limit: 240
    t.decimal "default_invoice_to", precision: 38
    t.decimal "default_report_to", precision: 38
    t.string "logo_url", limit: 30
    t.string "short_name", limit: 50
    t.decimal "showcostonreview", precision: 38
    t.decimal "waive_minimum_charge", precision: 38
    t.decimal "waive_disposal_charge", precision: 38
    t.decimal "dont_email_invoices", precision: 38, null: false
    t.decimal "purchase_order_required", precision: 38
    t.decimal "general_state_state_id", precision: 38
    t.datetime "datecreated", precision: 0
    t.decimal "minimum_invoice"
    t.decimal "minimum_sample"
    t.decimal "priority", precision: 38
    t.decimal "payment_required", precision: 38
    t.string "exchequer_location", limit: 10
    t.decimal "customer_category_id", precision: 38
    t.datetime "credit_review_date", precision: 0, null: false
    t.decimal "credit_check_status_id", precision: 8, null: false
  end

  create_table "sal.company_branches", primary_key: "branch_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 240
    t.string "address", limit: 240, null: false
    t.string "postcode", limit: 240
    t.string "phone", limit: 240, null: false
    t.string "fax", limit: 240
    t.string "branch_email", limit: 240
    t.decimal "default___discount"
    t.decimal "expired", precision: 38, null: false
    t.decimal "cmpny_company_id", precision: 38, null: false
    t.decimal "currency_currency_id", precision: 38
    t.decimal "supplier_state", precision: 38
    t.decimal "customer_state", precision: 38
    t.string "supplier_account", limit: 240
    t.string "createdby", limit: 240, null: false
    t.decimal "default_invoice_to", precision: 38
    t.decimal "default_report_to", precision: 38
    t.decimal "branch_view_id", precision: 38
    t.string "tacac", limit: 240
    t.decimal "default_vat_rate"
    t.decimal "general_state_state_id", precision: 38
    t.datetime "online_invoice_start_date", precision: 0
    t.datetime "datecreated", precision: 0
    t.datetime "new_date", precision: 0
    t.datetime "last_job_date", precision: 0
    t.string "exchequer_code", limit: 50
    t.string "exchequer_vat_code", limit: 3
    t.string "vat_text", limit: 300
    t.index ["cmpny_company_id"], name: "archive_results_branch_company"
  end

  create_table "sal.company_group", primary_key: "group_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "group_name", limit: 240, null: false
    t.decimal "expired", precision: 38, null: false
    t.decimal "our_group", precision: 38, null: false
  end

  create_table "sal.company_to_group", primary_key: "company_to_group_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "group_group_id", precision: 38, null: false
    t.decimal "company_company_id", precision: 38, null: false
    t.datetime "when_created", precision: 0, null: false
    t.datetime "when_expired", precision: 0
    t.index ["company_company_id"], name: "index_company_to_group_on_company_company_id"
  end

  create_table "sal.contacts", primary_key: "contact_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "email", limit: 240
    t.string "fax", limit: 240
    t.string "phone", limit: 240
    t.string "role", limit: 240
    t.decimal "expired", precision: 38, null: false
    t.decimal "com_branch_id", precision: 38, null: false
    t.decimal "person_person_id", precision: 38, null: false
    t.string "mobile", limit: 240
    t.string "createdby", limit: 240, null: false
    t.datetime "datecreated", precision: 0
    t.decimal "default_report_to", precision: 38
    t.decimal "default_invoice_to", precision: 38
    t.string "extension", limit: 240
    t.decimal "general_state_state_id", precision: 38
    t.index ["com_branch_id"], name: "archive_results_contact_branch"
  end

  create_table "sal.correspondence", primary_key: "correspondence_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.datetime "created_date", precision: 0, null: false
    t.datetime "updated_at", precision: 0, null: false
  end

  create_table "sal.correspondence_note", primary_key: "note_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "correspondence_id", precision: 38, null: false
    t.string "creator", limit: 240, null: false
    t.datetime "created_date", precision: 0, null: false
    t.datetime "correspondence_date", precision: 0
    t.string "note", limit: 4000, null: false
    t.datetime "due_date", precision: 0
    t.string "attn_for", limit: 2000
    t.decimal "current_state", precision: 38
    t.decimal "pinned", precision: 38
    t.index ["correspondence_id"], name: "index_correspondence_note_on_correspondence_id"
  end

  create_table "sal.correspondence_state", primary_key: "state_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.datetime "when_changed", precision: 0, null: false
    t.string "who_changed", limit: 240, null: false
    t.decimal "correspondence_note_id", precision: 38, null: false
    t.decimal "current_state", precision: 38, null: false
    t.index ["correspondence_note_id"], name: "index_correspondence_state_on_correspondence_note_id"
  end

  create_table "sal.correspondence_state_names", primary_key: "state_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "state_name", limit: 240, null: false
    t.string "state_colour", limit: 240
  end

  create_table "sal.credit_check_status", primary_key: "credit_check_status_id", id: :decimal, force: :cascade do |t|
    t.string "credit_check_status", limit: 200, null: false
    t.decimal "expired"
    t.decimal "credit_warn"
    t.decimal "stop_job"
  end

  create_table "sal.currencies", primary_key: "currency_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "currency_name", limit: 240, null: false
    t.string "currency_string", limit: 240, null: false
    t.decimal "buy_exchange_rate", null: false
    t.decimal "sell_exchange_rate"
    t.decimal "minimum_commission"
    t.decimal "break_value_1"
    t.decimal "buy_break_rate_1"
    t.decimal "sell_break_rate_1"
    t.decimal "break_value_2"
    t.decimal "buy_break_rate_2"
    t.decimal "sell_break_rate_2"
    t.decimal "break_value_3"
    t.decimal "buy_break_rate_3"
    t.decimal "sell_break_rate_3"
  end

  create_table "sal.extraction_techniques", primary_key: "extraction_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "full_name", limit: 240, null: false
    t.string "short_name", limit: 6, null: false
    t.decimal "expired", precision: 38, null: false
    t.string "who_created", limit: 240, null: false
    t.datetime "when_created", precision: 0, null: false
    t.decimal "to_matrix", precision: 38
    t.string "extraction_comment", limit: 240
    t.string "dataloadname", limit: 10
  end

  create_table "sal.invoice_delivery", primary_key: "delivery_id", id: :decimal, force: :cascade do |t|
    t.decimal "invoice_invoice_id", precision: 38, null: false
    t.decimal "method_method_id", null: false
    t.string "who_requested", limit: 80
    t.datetime "when_requested", precision: 0, null: false
    t.datetime "when_delivered", precision: 0
    t.decimal "cancelled", null: false
    t.decimal "job_job_id", precision: 38
    t.string "email_address", limit: 240
  end

  create_table "sal.invoice_items", primary_key: "invoice_item_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "expired", precision: 38, null: false
    t.string "actioner", limit: 240, null: false
    t.datetime "when_created", precision: 0, null: false
    t.decimal "invitem_count", null: false
    t.decimal "value", null: false
    t.decimal "testnname_test_and_name_id", precision: 38, null: false
    t.decimal "invoice_invoice_id", precision: 38, null: false
    t.decimal "quoteitem_item_id", precision: 38
    t.index ["invoice_invoice_id"], name: "archive_invoice_items_invoice"
  end

  create_table "sal.invoice_types", primary_key: "invoice_type_id", id: :decimal, force: :cascade do |t|
    t.string "name", limit: 240, null: false
  end

  create_table "sal.invoices", primary_key: "invoice_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "actioner", limit: 240, null: false
    t.datetime "when_invoiced", precision: 0, null: false
    t.decimal "invoiced_value", null: false
    t.decimal "invoiced_premium", null: false
    t.decimal "jsn_state_id", precision: 38, null: false
    t.decimal "invoice_invoice_id", precision: 38
    t.decimal "invtype_invoice_type_id"
    t.decimal "cntct_contact_id", precision: 38
    t.decimal "send_invoice_to", precision: 38
    t.decimal "wave_premium"
    t.decimal "minimum_charge"
    t.decimal "vat_rate"
    t.decimal "invoice_currency_id", precision: 38
    t.decimal "display_currency_id", precision: 38
    t.decimal "invoicecontact"
    t.decimal "showsamples"
    t.decimal "invoice_query_number"
    t.decimal "invoice_number"
    t.string "invoice_prefix", limit: 6
    t.string "invoice_postfix", limit: 6
    t.decimal "working_days"
    t.datetime "last_seen", precision: 0
    t.decimal "minimum_sample"
    t.decimal "minimum_adjustment"
  end

  create_table "sal.invoices_to_jobs", primary_key: "invoice_to_job_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "expired", precision: 38, null: false
    t.string "actioner", limit: 240, null: false
    t.datetime "whencreated", precision: 0, null: false
    t.decimal "invoice_invoice_id", precision: 38, null: false
    t.decimal "jobissue_jobissue_id", precision: 38, null: false
    t.decimal "combined", precision: 38
    t.decimal "associated_invoice", precision: 38
    t.index ["invoice_invoice_id"], name: "archive_invoices_to_jobs_invoice"
    t.index ["jobissue_jobissue_id"], name: "archive_invoices_to_jobs_jobissue"
  end

  create_table "sal.job_state", primary_key: "state_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "reason_for_change", limit: 240
    t.decimal "current_state", precision: 38, null: false
    t.datetime "date_of_change", precision: 0, null: false
    t.string "who_changed_it", limit: 240, null: false
    t.decimal "jobissue_jobissue_id", precision: 38
    t.decimal "expired", precision: 38, null: false
    t.decimal "cntct_contact_id", precision: 38
    t.index ["jobissue_jobissue_id"], name: "index_job_state_on_jobissue_jobissue_id"
  end

  create_table "sal.job_state_names", primary_key: "state_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "state_name", limit: 240, null: false
    t.string "state_definition", limit: 1000
    t.string "state_group", limit: 240, null: false
    t.string "creator", limit: 240, null: false
    t.datetime "when_created", precision: 0, null: false
    t.string "accessible_by", limit: 240
    t.decimal "expired", precision: 38, null: false
    t.decimal "state_group_order", precision: 38
  end

  create_table "sal.jobissue", primary_key: "jobissue_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "com_branch_id", precision: 38, null: false
    t.datetime "date_logged_in", precision: 0, null: false
    t.string "logged_in_by", limit: 240, null: false
    t.string "inspected_by", limit: 240, null: false
    t.decimal "invoiced", precision: 38
    t.decimal "issue_number", null: false
    t.decimal "number_of_samples_expected", null: false
    t.string "customer_purchase_order", limit: 240
    t.string "customer_reference", limit: 240
    t.string "notes", limit: 1000
    t.string "project_site", limit: 240
    t.string "reason_for_modifications", limit: 240
    t.datetime "report_due", precision: 0, null: false
    t.decimal "turn_around_time"
    t.decimal "job_job_id", precision: 38, null: false
    t.decimal "current_state", precision: 38
    t.decimal "invoiced_value"
    t.decimal "invoiced_premium"
    t.decimal "expected_value"
    t.decimal "expected_premium"
    t.decimal "cntct_contact_id", precision: 38
    t.decimal "jsn_state_id", precision: 38
    t.datetime "analysis_due", precision: 0
    t.string "project_id", limit: 240
    t.index ["job_job_id"], name: "archive_jobissue_job"
  end

  create_table "sal.jobissue_to_correspondence", primary_key: "j2c_id", id: :decimal, force: :cascade do |t|
    t.decimal "correspondence_id", null: false
    t.decimal "jobissue_jobissue_id", precision: 38, null: false
    t.datetime "expired", precision: 0
    t.index ["jobissue_jobissue_id"], name: "index_jobissue_to_correspondence_on_jobissue_jobissue_id"
  end

  create_table "sal.jobs", primary_key: "job_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "job_job_id", precision: 38
    t.decimal "quote_quote_id", precision: 38, null: false
    t.decimal "invoice_to", precision: 38
    t.decimal "report_to", precision: 38
    t.decimal "dispatch_report_to", precision: 38
    t.decimal "dispatch_invoice_to", precision: 38
    t.decimal "priority"
    t.decimal "current_issue"
    t.decimal "salesman_id", precision: 38
    t.decimal "duration_offset"
    t.index ["job_job_id"], name: "job_job_uk", unique: true
  end

  create_table "sal.matrix", primary_key: "matrix_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "matrix_name", limit: 240, null: false
    t.decimal "sample_density"
    t.decimal "expired", precision: 38, null: false
    t.string "actioner", limit: 240, null: false
    t.datetime "when_created", precision: 0, null: false
    t.string "dataloadname", limit: 9
    t.decimal "requires_date_sampled"
  end

  create_table "sal.people", primary_key: "person_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "title", limit: 10
    t.string "firstname", limit: 240
    t.string "middlename", limit: 240
    t.string "surname", limit: 240, null: false
    t.string "height", limit: 240
    t.string "weight", limit: 240
    t.decimal "shoe_size"
    t.string "mothers_maiden_name", limit: 240
    t.string "person_type", limit: 10, null: false
    t.decimal "expired", precision: 38, null: false
    t.string "createdby", limit: 240, null: false
    t.string "name_string", limit: 240, null: false
    t.string "username", limit: 240
  end

  create_table "sal.pricebreak", primary_key: "pricebreak_id", id: :decimal, force: :cascade do |t|
    t.decimal "quotegroup_quotegroup_id", null: false
    t.decimal "expired", null: false
    t.decimal "breaklevel", null: false
    t.decimal "rate", null: false
    t.index ["quotegroup_quotegroup_id"], name: "archive_pricebreak_group"
  end

  create_table "sal.product", primary_key: "product_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "product_description", limit: 240, null: false
    t.decimal "stock_stock_code", precision: 38, null: false
    t.string "supplier_order_code", limit: 240
    t.decimal "units_on_order", null: false
    t.decimal "lead_time", null: false
    t.decimal "unit_price", null: false
    t.decimal "cntct_contact_id", precision: 38, null: false
    t.decimal "discontinued", precision: 38, null: false
    t.decimal "quantity_per_order", null: false
    t.string "manufacturers_code", limit: 240
    t.decimal "standard_order_multiple", null: false
    t.decimal "created_by", precision: 38, null: false
  end

  create_table "sal.quote_items", primary_key: "item_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "turn_around_time", precision: 38
    t.decimal "quote_price", null: false
    t.decimal "no_of_duplicates", precision: 38
    t.decimal "expected_no_of_samples", precision: 38
    t.string "quoteitem_comment", limit: 240
    t.decimal "expired", precision: 38, null: false
    t.decimal "attempt_attempt_id", precision: 38, null: false
    t.decimal "discount_rate"
    t.decimal "suite_suite_id", precision: 38
    t.string "associated_text", limit: 240
    t.decimal "position", precision: 38
    t.decimal "testnname_test_and_name_id", precision: 38
    t.decimal "price_level_2_ticked", precision: 38
    t.decimal "price_level_2_break", precision: 38
    t.decimal "price_level_2_price"
    t.decimal "price_level_3_ticked", precision: 38
    t.decimal "price_level_3_break", precision: 38
    t.decimal "price_level_3_price"
    t.decimal "price_level_4_price"
    t.decimal "price_level_4_ticked", precision: 38
    t.decimal "price_level_4_break", precision: 38
    t.decimal "trigger_level", precision: 38
    t.decimal "product_product_id"
    t.decimal "quotegroup_quotegroup_id"
    t.decimal "hidden", null: false
    t.decimal "subcontracted"
    t.decimal "quote_price_old"
    t.decimal "quote_price_by"
    t.datetime "quote_price_updated", precision: 0
    t.decimal "quote_price_old2"
    t.decimal "quote_price_bkup"
    t.decimal "quote_price_by_2026"
    t.decimal "quote_price_by_2026_new"
    t.decimal "quote_price_2026_old"
    t.decimal "quote_price_2026_new"
    t.string "update_2026_nov_flag", limit: 1
    t.index ["attempt_attempt_id"], name: "archive_quote_items_attempt"
    t.index ["quotegroup_quotegroup_id"], name: "archive_quote_items_group"
  end

  create_table "sal.quotegroup", primary_key: "quotegroup_id", id: :decimal, force: :cascade do |t|
    t.string "group_name", limit: 240, null: false
    t.decimal "attempt_attempt_id", precision: 38, null: false
    t.decimal "matrix_matrix_id", precision: 38, null: false
    t.decimal "sort_order", null: false
    t.decimal "suite_suite_id", precision: 38
    t.decimal "created_by", null: false
    t.datetime "expired", precision: 0
    t.decimal "quote_as_group"
    t.string "group_comment", limit: 240
    t.decimal "expand_inline"
    t.string "associated_text", limit: 240
    t.decimal "expected_no_of_samples"
    t.decimal "quoteitem_count"
    t.decimal "parent_quotegroup"
    t.index ["attempt_attempt_id"], name: "archive_quotegroup_attempt"
    t.index ["parent_quotegroup"], name: "archive_quotegroup_parent"
  end

  create_table "sal.quotes", primary_key: "quote_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "current_attempt", precision: 38
    t.decimal "current_state", precision: 38
    t.decimal "job_number", precision: 38
    t.decimal "sub_contracted", precision: 38
    t.datetime "creation_date", precision: 0, null: false
    t.decimal "cntct_contact_id", precision: 38, null: false
    t.decimal "contact_view_id", precision: 38, null: false
    t.datetime "first_job_date", precision: 0
  end

  create_table "sal.receipts", primary_key: "recieve_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "received_by", limit: 240, null: false
    t.datetime "date_received", precision: 0, null: false
    t.decimal "number_of_items", precision: 38, null: false
    t.string "description_of_items", limit: 240, null: false
    t.string "carrier", limit: 240
    t.string "carrier_reference", limit: 240
    t.decimal "class_of_item", precision: 38, null: false
    t.string "sender", limit: 240
    t.string "sender_reference", limit: 240
    t.string "attention_of_user", limit: 240
    t.string "purchase_order_reference", limit: 240
    t.decimal "job_job_id", precision: 38
    t.decimal "need_quote", precision: 38, null: false
    t.string "reason", limit: 2000
    t.decimal "cntct_contact_id", precision: 38
    t.decimal "used_up", precision: 38
  end

  create_table "sal.receipts_to_jobs", primary_key: "receipt_to_job_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "expired", precision: 38, null: false
    t.string "whoattached", limit: 240, null: false
    t.datetime "whenattached", precision: 0, null: false
    t.decimal "job_job_id", precision: 38, null: false
    t.decimal "receive_recieve_id", precision: 38, null: false
    t.decimal "cntct_contact_id", precision: 38
    t.index ["job_job_id"], name: "archive_receipts_to_jobs_job"
  end

  create_table "sal.report", primary_key: "report_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "who", limit: 25, null: false
    t.datetime "whencreated", precision: 0, null: false
    t.decimal "jobissue_jobissue_id", precision: 38
    t.decimal "jsn_state_id", precision: 38
    t.decimal "reporttype_reporttype_id", precision: 38
    t.string "reportnote", limit: 255
    t.decimal "reportissue", precision: 38
    t.decimal "version", precision: 38
    t.string "title_prefix", limit: 100
    t.string "title_postfix", limit: 100
    t.decimal "dawn_api_flag", precision: 38
    t.index ["jobissue_jobissue_id"], name: "archive_reports_jobissue"
  end

  create_table "sal.sample_classification", primary_key: "class_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "description", limit: 240, null: false
    t.string "ags_code", limit: 240, null: false
    t.decimal "com_branch_id", precision: 38, null: false
    t.decimal "classgroup_group_id", precision: 38, null: false
    t.decimal "validationstate"
  end

  create_table "sal.sample_issue", primary_key: "sample_issue_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "sample_sample_id", precision: 38, null: false
    t.decimal "jobissue_jobissue_id", precision: 38, null: false
    t.decimal "expired", precision: 38, null: false
    t.decimal "subcontrct_subcontract_id", precision: 38
    t.datetime "expired_date", precision: 0
    t.index ["jobissue_jobissue_id"], name: "archive_sample_issue_jobissue"
    t.index ["sample_sample_id"], name: "archive_sample_issue_sample"
  end

  create_table "sal.sample_storage", primary_key: "storage_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "storage_text", limit: 240, null: false
    t.string "actioner", limit: 240, null: false
    t.datetime "when_created", precision: 0, null: false
    t.decimal "expired", precision: 38, null: false
  end

  create_table "sal.sample_to_correspondence", primary_key: "s2c_id", id: :decimal, force: :cascade do |t|
    t.decimal "correspondence_id", null: false
    t.decimal "sample_sample_id", precision: 38, null: false
    t.datetime "expired", precision: 0
    t.index ["sample_sample_id"], name: "index_sample_to_correspondence_on_sample_sample_id"
  end

  create_table "sal.sample_types", primary_key: "type_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "code", limit: 240, null: false
    t.string "description", limit: 240, null: false
    t.decimal "chargable", null: false
  end

  create_table "sal.sampleattribute", primary_key: "sampleattribute_id", id: :decimal, force: :cascade do |t|
    t.decimal "barcodefield_barcodefield_id", null: false
    t.string "value", limit: 140
    t.decimal "expired", null: false
    t.decimal "sample_sample_id", null: false
    t.datetime "whencreated", precision: 0
    t.string "whocreated", limit: 12
    t.string "explanation", limit: 50
    t.decimal "locked", null: false
    t.index ["sample_sample_id"], name: "archive_sampleattribute_sample"
  end

  create_table "sal.samples", primary_key: "sample_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "storage", precision: 38, null: false
    t.string "customer_ref", limit: 240
    t.string "condition_of_sample", limit: 240
    t.decimal "on_hold", precision: 38, null: false
    t.decimal "combined_sample", precision: 38
    t.decimal "sample_sample_id", precision: 38
    t.decimal "suite_suite_id", precision: 38
    t.decimal "expired", precision: 38, null: false
    t.decimal "sample_number", null: false
    t.string "actioner", limit: 240
    t.datetime "when_created", precision: 0
    t.string "testnname_string", limit: 2000
    t.string "storage_x", limit: 4
    t.decimal "storage_y", precision: 5
    t.string "customer_depth", limit: 240
    t.string "customer_location", limit: 240
    t.decimal "trivialmat_trivial_id", precision: 38, null: false
    t.decimal "leachate_parent", precision: 38
    t.decimal "extraction_extraction_id", precision: 38
    t.string "northing", limit: 240
    t.datetime "sampled_date", precision: 0
    t.string "sampler", limit: 240
    t.string "easting", limit: 240
    t.decimal "client_class", precision: 38
    t.decimal "our_class", precision: 38
    t.decimal "wind_wind_id", precision: 38
    t.decimal "outlook_outlook_id", precision: 38
    t.decimal "sampletype_type_id", precision: 38
    t.string "elevation", limit: 240
    t.decimal "sample_view_id", precision: 38
    t.string "dawn_api_flag", limit: 1
  end

  create_table "sal.standard_turn_arounds", primary_key: "std_turn_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "turnaround_days", precision: 38, null: false
    t.decimal "surcharge", null: false
    t.decimal "cmpny_company_id", precision: 38
    t.datetime "date_created", precision: 0, null: false
    t.string "who_created", limit: 240, null: false
    t.decimal "expired", precision: 38, null: false
    t.decimal "default_turnaround", precision: 38, null: false
  end

  create_table "sal.subcontracttype", primary_key: "subcontracttype_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 50
    t.decimal "expired", precision: 38
    t.string "reportcode", limit: 3
    t.string "description", limit: 240
  end

  create_table "sal.techniques", primary_key: "techniqueid", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "technique_name", limit: 240, null: false
    t.string "short_technique_name", limit: 240, null: false
    t.decimal "expired", precision: 38, null: false
    t.string "who_created", limit: 240, null: false
    t.datetime "when_created", precision: 0, null: false
    t.string "prefix", limit: 240
    t.string "postfix", limit: 240
    t.decimal "sort_order", precision: 38
    t.string "default_dataloadname", limit: 5
    t.decimal "subcontracted_to", precision: 3
    t.decimal "plate_weight"
  end

  create_table "sal.test_on_sample_type", primary_key: "type_id", id: :decimal, force: :cascade do |t|
    t.string "type_name", limit: 240, null: false
  end

  create_table "sal.test_type", primary_key: "test_type_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "test_type_name", limit: 240, null: false
    t.decimal "expired", precision: 38, null: false
    t.string "whocreated", limit: 240, null: false
    t.datetime "whencreated", precision: 0, null: false
  end

  create_table "sal.testnames", primary_key: "testname_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "short_test_name", limit: 240, null: false
    t.decimal "expired", precision: 38, null: false
    t.string "full_test_name", limit: 240, null: false
    t.string "phonetic_name", limit: 240, null: false
    t.string "personnel", limit: 240, null: false
    t.datetime "testname_date", precision: 0, null: false
    t.decimal "preferred", precision: 38, null: false
    t.string "acronym_name", limit: 240
    t.decimal "cas_number_1", precision: 38
    t.decimal "cas_number_2", precision: 38
    t.decimal "cas_number_3", precision: 38
    t.decimal "testnaming_naming_id", precision: 38
    t.decimal "test_type_test_type_id", precision: 38
    t.decimal "extraction_extraction_id", precision: 38
    t.decimal "molecular_weight"
    t.decimal "cas_sum", precision: 38
  end

  create_table "sal.testresults", primary_key: "test_result_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.datetime "date_of_test", precision: 0, null: false
    t.string "analyst", limit: 240, null: false
    t.decimal "result_type", precision: 38
    t.decimal "result_value"
    t.decimal "result_top_units", precision: 38
    t.decimal "result_bottom_units", precision: 38
    t.decimal "state_of_result", precision: 38, null: false
    t.decimal "extractest_test_on_sample_id", precision: 38
    t.decimal "equipment_equipment_id", precision: 38
    t.decimal "not_detected", precision: 38
    t.decimal "no_result_obtained", precision: 38
    t.decimal "testname_testname_id", precision: 38
    t.decimal "reported_lod"
    t.decimal "recovery"
    t.decimal "uncertainty"
    t.decimal "sampling_recovery"
    t.decimal "upload_result_id", precision: 38
    t.decimal "qc_result_id", precision: 38
    t.decimal "accreditation_id", precision: 38
    t.string "ashby_api_result", limit: 1
    t.index ["extractest_test_on_sample_id"], name: "archive_results_testaliquot"
  end

  create_table "sal.tests", primary_key: "test_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "individual_analysis_time", precision: 38
    t.decimal "report_preparation_time", precision: 38
    t.decimal "default_lod_units_bottom", precision: 38
    t.decimal "default_lod_units_top", precision: 38
    t.decimal "default_reporting_units_top", precision: 38
    t.decimal "uncertainty_units_bottom", precision: 38
    t.decimal "uncertainty_units_top", precision: 38
    t.decimal "uncertainty_calculation", precision: 38
    t.string "method_summary_link", limit: 240
    t.decimal "expired", precision: 38, null: false
    t.decimal "parallel_processing_time", precision: 38
    t.decimal "default_lod"
    t.decimal "default_reporting_units_bottom", precision: 38
    t.decimal "uncertainty"
    t.decimal "lod_is_changeable", precision: 38
    t.string "sop_link", limit: 240
    t.decimal "max_detection"
    t.decimal "glp", precision: 38
    t.decimal "price_priceid", precision: 38
    t.decimal "matrix_matrix_id", precision: 38, null: false
    t.decimal "accredited_accreditation_id", precision: 38, null: false
    t.decimal "technique_techniqueid", precision: 38, null: false
    t.decimal "suite_suite_id", precision: 38
    t.decimal "current_state", precision: 38
    t.string "actioner", limit: 240
    t.datetime "when_created", precision: 0
    t.decimal "significant_figures", precision: 38
    t.decimal "maximum_decimal_places", precision: 38
    t.decimal "extraction_extraction_id", precision: 38
    t.decimal "for_validation", null: false
    t.decimal "old_accred_accred_id"
    t.decimal "old_tech_id"
  end

  create_table "sal.tests_and_names", primary_key: "test_and_name_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "expired", precision: 38, null: false
    t.decimal "test_test_id", precision: 38, null: false
    t.decimal "testname_testname_id", precision: 38, null: false
    t.decimal "limit_of_reporting"
    t.decimal "reporting_units_top", precision: 38
    t.decimal "reporting_units_bottom", precision: 38
    t.decimal "stock_stock_code", precision: 38
  end

  create_table "sal.tests_on_aliquot", primary_key: "test_on_sample_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "test_part_of_suite", precision: 38
    t.decimal "extract_aliquiot_id", precision: 38, null: false
    t.decimal "testnname_test_and_name_id", precision: 38, null: false
    t.decimal "suite_suite_id", precision: 38
    t.decimal "show", precision: 38
    t.decimal "price", null: false
    t.decimal "expired", precision: 38
    t.decimal "current_state", precision: 38
    t.decimal "omit", precision: 38
    t.decimal "state_name_local", precision: 38
    t.decimal "product_product_id", precision: 38
    t.decimal "test_on_aliquot_id", precision: 38
    t.index ["extract_aliquiot_id"], name: "archive_testaliquot_aliquot"
  end

  create_table "sal.tests_on_aliquot_state_names", primary_key: "name_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 240, null: false
    t.string "personel", limit: 240
    t.decimal "expired", precision: 38
    t.datetime "created", precision: 0
    t.datetime "deleted", precision: 0
    t.string "short_name", limit: 30
    t.string "description", limit: 200
  end

  create_table "sal.tests_on_samples", primary_key: "test_on_sample_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "sample_sample_id", precision: 38
    t.decimal "expired", precision: 38, null: false
    t.decimal "quoteitem_item_id", precision: 38, null: false
    t.decimal "product_product_id"
    t.decimal "type_type_id"
    t.index ["sample_sample_id"], name: "archive_tests_on_samples_sample"
  end

  create_table "sal.trivial_matrix", primary_key: "trivial_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "trivial_name", limit: 240, null: false
    t.string "creator", limit: 240, null: false
    t.datetime "when_created", precision: 0, null: false
    t.decimal "expired", precision: 38, null: false
    t.decimal "matrix_matrix_id", precision: 38, null: false
    t.decimal "regulatory_trivial", null: false
  end

  create_table "sal.turn_around", primary_key: "turn_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "stdturn_std_turn_id", precision: 38, null: false
    t.decimal "expired", precision: 38, null: false
    t.decimal "attempt_attempt_id", precision: 38, null: false
    t.index ["attempt_attempt_id"], name: "archive_turnaround_attempt"
  end

  create_table "sal.units", primary_key: "units_id", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 240, null: false
    t.decimal "multiplier", null: false
    t.string "textname", limit: 240
    t.decimal "base_unit_id"
  end

  add_foreign_key "sal.aliquots", "sal.extraction_techniques", column: "extraction_extraction_id", primary_key: "extraction_id"
  add_foreign_key "sal.aliquots", "sal.samples", column: "sample_sample_id", primary_key: "sample_id"
  add_foreign_key "sal.attempts", "sal.quotes", column: "quote_quote_id", primary_key: "quote_id", name: "attempt_quote_fk"
  add_foreign_key "sal.caveattoresult", "sal.caveat", column: "caveat_caveat_id", primary_key: "caveat_id"
  add_foreign_key "sal.caveattoresult", "sal.testresults", column: "testresult_testresult_id", primary_key: "test_result_id"
  add_foreign_key "sal.company_branches", "sal.companies", column: "cmpny_company_id", primary_key: "company_id"
  add_foreign_key "sal.contacts", "sal.company_branches", column: "com_branch_id", primary_key: "branch_id"
  add_foreign_key "sal.extraction_techniques", "sal.trivial_matrix", column: "to_matrix", primary_key: "trivial_id", name: "extraction_trivialmat_fk"
  add_foreign_key "sal.invoice_items", "sal.invoices", column: "invoice_invoice_id", primary_key: "invoice_id", name: "invitem_invoice_fk"
  add_foreign_key "sal.invoice_items", "sal.quote_items", column: "quoteitem_item_id", primary_key: "item_id", name: "sys_c0027518"
  add_foreign_key "sal.invoice_items", "sal.tests_and_names", column: "testnname_test_and_name_id", primary_key: "test_and_name_id", name: "invitem_testnname_fk"
  add_foreign_key "sal.invoices", "sal.invoices", column: "invoice_invoice_id", primary_key: "invoice_id", name: "invoice_invoice_fk"
  add_foreign_key "sal.invoices_to_jobs", "sal.invoices", column: "associated_invoice", primary_key: "invoice_id", name: "invtojob_invoice_fk2"
  add_foreign_key "sal.invoices_to_jobs", "sal.invoices", column: "invoice_invoice_id", primary_key: "invoice_id", name: "invtojob_invoice_fk"
  add_foreign_key "sal.invoices_to_jobs", "sal.jobissue", column: "jobissue_jobissue_id", primary_key: "jobissue_id", name: "invtojob_jobissue_fk"
  add_foreign_key "sal.jobissue", "sal.jobs", column: "job_job_id", primary_key: "job_id", name: "jobissue_job_fk"
  add_foreign_key "sal.jobs", "sal.jobissue", column: "current_issue", primary_key: "jobissue_id", name: "sys_c0027535", deferrable: :deferred
  add_foreign_key "sal.jobs", "sal.quotes", column: "quote_quote_id", primary_key: "quote_id", name: "job_quote_fk"
  add_foreign_key "sal.pricebreak", "sal.quotegroup", column: "quotegroup_quotegroup_id", primary_key: "quotegroup_id", name: "sys_c0028126"
  add_foreign_key "sal.quote_items", "sal.attempts", column: "attempt_attempt_id", primary_key: "attempt_id", name: "quoteitem_attempt_fk"
  add_foreign_key "sal.quote_items", "sal.quotegroup", column: "quotegroup_quotegroup_id", primary_key: "quotegroup_id", name: "sys_c0027577"
  add_foreign_key "sal.quote_items", "sal.tests_and_names", column: "testnname_test_and_name_id", primary_key: "test_and_name_id", name: "quoteitem_testnname_fk"
  add_foreign_key "sal.quotegroup", "sal.attempts", column: "attempt_attempt_id", primary_key: "attempt_id", name: "sys_c0028124"
  add_foreign_key "sal.quotegroup", "sal.matrix", column: "matrix_matrix_id", primary_key: "matrix_id", name: "sys_c0028123"
  add_foreign_key "sal.quotegroup", "sal.quotegroup", column: "parent_quotegroup", primary_key: "quotegroup_id", name: "sys_c0028125"
  add_foreign_key "sal.quotes", "sal.attempts", column: "current_attempt", primary_key: "attempt_id", name: "quote_attempt_fk", deferrable: :deferred
  add_foreign_key "sal.receipts_to_jobs", "sal.jobs", column: "job_job_id", primary_key: "job_id", name: "receiptjob_job_fk"
  add_foreign_key "sal.receipts_to_jobs", "sal.receipts", column: "receive_recieve_id", primary_key: "recieve_id", name: "receiptjob_receive_fk"
  add_foreign_key "sal.report", "sal.jobissue", column: "jobissue_jobissue_id", primary_key: "jobissue_id"
  add_foreign_key "sal.sample_issue", "sal.jobissue", column: "jobissue_jobissue_id", primary_key: "jobissue_id", name: "sampissue_jobissue_fk"
  add_foreign_key "sal.sample_issue", "sal.samples", column: "sample_sample_id", primary_key: "sample_id", name: "sampissue_sample_fk"
  add_foreign_key "sal.sampleattribute", "sal.barcodefield", column: "barcodefield_barcodefield_id", primary_key: "barcodefield_id", name: "sys_c0027960"
  add_foreign_key "sal.sampleattribute", "sal.samples", column: "sample_sample_id", primary_key: "sample_id", name: "sys_c0027959"
  add_foreign_key "sal.samples", "sal.extraction_techniques", column: "extraction_extraction_id", primary_key: "extraction_id", name: "sample_extraction_fk"
  add_foreign_key "sal.samples", "sal.sample_classification", column: "client_class", primary_key: "class_id", name: "sample_sampleclas_fk"
  add_foreign_key "sal.samples", "sal.sample_classification", column: "our_class", primary_key: "class_id", name: "sample_sampleclas_fk2"
  add_foreign_key "sal.samples", "sal.sample_types", column: "sampletype_type_id", primary_key: "type_id", name: "sample_sampletype_fk"
  add_foreign_key "sal.samples", "sal.samples", column: "leachate_parent", primary_key: "sample_id", name: "sample_sample_fk2"
  add_foreign_key "sal.samples", "sal.samples", column: "sample_sample_id", primary_key: "sample_id", name: "sample_sample_fk"
  add_foreign_key "sal.samples", "sal.samples", column: "sample_view_id", primary_key: "sample_id", name: "sys_c0051987"
  add_foreign_key "sal.samples", "sal.trivial_matrix", column: "trivialmat_trivial_id", primary_key: "trivial_id", name: "sample_trivialmat_fk"
  add_foreign_key "sal.testresults", "sal.testnames", column: "testname_testname_id", primary_key: "testname_id"
  add_foreign_key "sal.testresults", "sal.tests_on_aliquot", column: "extractest_test_on_sample_id", primary_key: "test_on_sample_id"
  add_foreign_key "sal.tests", "sal.accreditation", column: "accredited_accreditation_id", primary_key: "accreditation_id", name: "test_accredited_fk"
  add_foreign_key "sal.tests", "sal.matrix", column: "matrix_matrix_id", primary_key: "matrix_id", name: "test_matrix_fk"
  add_foreign_key "sal.tests", "sal.techniques", column: "technique_techniqueid", primary_key: "techniqueid", name: "test_technique_fk"
  add_foreign_key "sal.tests", "sal.units", column: "default_lod_units_bottom", primary_key: "units_id", name: "test_units_fk4"
  add_foreign_key "sal.tests", "sal.units", column: "default_lod_units_top", primary_key: "units_id", name: "test_units_fk3"
  add_foreign_key "sal.tests", "sal.units", column: "default_reporting_units_bottom", primary_key: "units_id", name: "test_units_fk2"
  add_foreign_key "sal.tests", "sal.units", column: "default_reporting_units_top", primary_key: "units_id", name: "test_units_fk"
  add_foreign_key "sal.tests", "sal.units", column: "uncertainty_units_bottom", primary_key: "units_id", name: "test_units_fk6"
  add_foreign_key "sal.tests", "sal.units", column: "uncertainty_units_top", primary_key: "units_id", name: "test_units_fk5"
  add_foreign_key "sal.tests_and_names", "sal.testnames", column: "testname_testname_id", primary_key: "testname_id", name: "testnname_testname_fk"
  add_foreign_key "sal.tests_and_names", "sal.tests", column: "test_test_id", primary_key: "test_id", name: "testnname_test_fk"
  add_foreign_key "sal.tests_and_names", "sal.units", column: "reporting_units_bottom", primary_key: "units_id", name: "testnname_units_fk2"
  add_foreign_key "sal.tests_and_names", "sal.units", column: "reporting_units_top", primary_key: "units_id", name: "testnname_units_fk"
  add_foreign_key "sal.tests_on_aliquot", "sal.aliquots", column: "extract_aliquiot_id", primary_key: "aliquiot_id"
  add_foreign_key "sal.tests_on_aliquot", "sal.tests_and_names", column: "testnname_test_and_name_id", primary_key: "test_and_name_id"
  add_foreign_key "sal.tests_on_samples", "sal.quote_items", column: "quoteitem_item_id", primary_key: "item_id", name: "test4samp_quoteitem_fk"
  add_foreign_key "sal.tests_on_samples", "sal.samples", column: "sample_sample_id", primary_key: "sample_id", name: "test4samp_sample_fk"
  add_foreign_key "sal.tests_on_samples", "sal.test_on_sample_type", column: "type_type_id", primary_key: "type_id", name: "sys_c0078621"
  add_foreign_key "sal.trivial_matrix", "sal.matrix", column: "matrix_matrix_id", primary_key: "matrix_id", name: "trivialmat_matrix_fk"
  add_foreign_key "sal.turn_around", "sal.attempts", column: "attempt_attempt_id", primary_key: "attempt_id", name: "turnaround_attempt_fk"
  add_foreign_key "sal.turn_around", "sal.standard_turn_arounds", column: "stdturn_std_turn_id", primary_key: "std_turn_id", name: "turnaround_stdturn_fk"

  create_table "sal_client.attribute_options", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 255
    t.decimal "product_barcodefield_id", precision: 38
    t.decimal "expired", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
  end

  create_table "sal_client.product_barcodefield_types", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 255
    t.decimal "expired", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
  end

  create_table "sal_client.product_barcodefields", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "product_name_id", precision: 38
    t.decimal "barcode_field_id", precision: 38
    t.decimal "expired", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
    t.string "default_value", limit: 255
    t.decimal "required", precision: 38
    t.decimal "clear_for_new_sample", precision: 38
    t.decimal "product_barcodefield_type_id", precision: 38
    t.decimal "sample_attribute_group_id", precision: 38
    t.decimal "default_attribute_option_id", precision: 38
  end

  create_table "sal_client.product_names", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 255
    t.decimal "quote_id", precision: 38
    t.decimal "company_id", precision: 38
    t.decimal "expired", precision: 38
    t.decimal "default_test_schedule_id", precision: 38
    t.datetime "last_registered_at", precision: 0
    t.decimal "sample_attributes_template", precision: 38
    t.datetime "updated_at", precision: 0
  end

  create_table "sal_client.products", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 255
    t.decimal "product_name_id", precision: 38
    t.decimal "expired", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
    t.decimal "trigger_set_id", precision: 38
    t.decimal "time_delay", precision: 38
    t.string "short_name", limit: 255
    t.decimal "company_id", precision: 38
    t.decimal "quote_id", precision: 38
    t.decimal "matrix_id", precision: 38
  end

  create_table "sal_client.registered_sample_attributes", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "value", limit: 255
    t.decimal "registered_sample_id", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
    t.decimal "attribute_option_id", precision: 38
    t.decimal "product_barcodefield_id", precision: 38
    t.index ["registered_sample_id"], name: "archive_registered_attributes"
  end

  create_table "sal_client.registered_sample_tests", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "registered_sample_id", precision: 38
    t.decimal "expired", precision: 38
    t.decimal "test_and_name_id", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
    t.decimal "price"
    t.decimal "quote_item_id", precision: 38
    t.index ["registered_sample_id"], name: "archive_registered_tests"
  end

  create_table "sal_client.registered_samples", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 255
    t.decimal "printed", precision: 1
    t.decimal "receipt_id", precision: 38
    t.decimal "product_id", precision: 38
    t.decimal "test_schedule_id", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
    t.decimal "sample_id", precision: 38
    t.decimal "Job_id", precision: 38
    t.decimal "contact_id", precision: 38
    t.decimal "quote_id", precision: 38
    t.datetime "date_of_test", precision: 0
    t.datetime "expired_at", precision: 0
    t.decimal "price"
    t.datetime "date_of_production", precision: 0
    t.decimal "retest_id", precision: 38
    t.decimal "testing_type_id", precision: 38
    t.decimal "trigger_set_id", precision: 38
    t.decimal "product_test_schedule_id", precision: 38
    t.decimal "registered_sample_study_id", precision: 38
    t.decimal "trivial_matrix_id", precision: 38
    t.decimal "product_name_id", precision: 38
    t.decimal "current_location_id", precision: 38
    t.index ["Job_id"], name: "archive_registered_job"
    t.index ["contact_id"], name: "archive_registered_contact"
    t.index ["created_at"], name: "archive_registered_created"
    t.index ["date_of_test"], name: "archive_registered_test_date"
    t.index ["sample_id"], name: "archive_registered_sample"
  end

  create_table "sal_client.test_schedules", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.string "name", limit: 255
    t.decimal "product_name_id", precision: 38
    t.decimal "expired", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
    t.decimal "template", precision: 38
    t.decimal "test_schedule_type_id", precision: 38
    t.decimal "company_id", precision: 38
    t.decimal "sample_attribute_group_id", precision: 38
    t.decimal "only_action_id", precision: 38
    t.decimal "trivial_matrix_id", precision: 38
    t.decimal "updated_test_schedule_id", precision: 38
    t.decimal "can_pick_tests", precision: 38
    t.decimal "default_trivial_override", precision: 38
    t.decimal "previous_test_schedule_id", precision: 38
  end

  create_table "sal_client.trigger_sets", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "company_id", precision: 38
    t.string "name", limit: 255
    t.decimal "expired", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
    t.string "colour", limit: 255
    t.decimal "trigger_set_type_id", precision: 38
    t.decimal "default_dilution_product_id", precision: 38
    t.decimal "previous_trigger_set_id", precision: 38
  end

  create_table "sal_client.trigger_values", id: { type: :decimal, precision: 38 }, force: :cascade do |t|
    t.decimal "trigger_set_id", precision: 38
    t.decimal "testname_id", precision: 38
    t.decimal "matrix_id", precision: 38
    t.decimal "min"
    t.decimal "max"
    t.decimal "expired", precision: 38
    t.datetime "created_at", precision: 0
    t.datetime "updated_at", precision: 0
    t.decimal "top_unit_id", precision: 38
    t.decimal "bottom_unit_id", precision: 38
    t.decimal "warning"
    t.string "username", limit: 255
    t.index ["trigger_set_id", "testname_id", "matrix_id"], name: "archive_trigger_lookup"
  end

  add_foreign_key "sal_client.product_barcodefields", "sal.barcodefield", column: "barcode_field_id", primary_key: "barcodefield_id"
  add_foreign_key "sal_client.product_barcodefields", "sal_client.product_barcodefield_types"
  add_foreign_key "sal_client.registered_sample_attributes", "sal_client.attribute_options"
  add_foreign_key "sal_client.registered_sample_attributes", "sal_client.product_barcodefields"
  add_foreign_key "sal_client.registered_sample_attributes", "sal_client.registered_samples"
  add_foreign_key "sal_client.registered_sample_tests", "sal_client.registered_samples"
  add_foreign_key "sal_client.registered_samples", "sal.contacts", primary_key: "contact_id"
  add_foreign_key "sal_client.registered_samples", "sal.receipts", primary_key: "recieve_id"
  add_foreign_key "sal_client.registered_samples", "sal.samples", primary_key: "sample_id"
  add_foreign_key "sal_client.registered_samples", "sal_client.product_names"
  add_foreign_key "sal_client.registered_samples", "sal_client.products"
  add_foreign_key "sal_client.registered_samples", "sal_client.test_schedules"
  add_foreign_key "sal_client.registered_samples", "sal_client.trigger_sets"
  add_foreign_key "sal_client.trigger_values", "sal_client.trigger_sets"
end
