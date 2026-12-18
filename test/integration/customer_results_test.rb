require "test_helper"

class CustomerResultsTest < ActionDispatch::IntegrationTest
  setup do
    @customer = ArchiveCustomer.create!(company_id: 1, name: "Customer A")
    ArchiveCustomer.create!(company_id: 2, name: "Customer B")
    sql = ActiveRecord::Base.connection
    sql.execute("INSERT INTO sal.companies (company_id, name, expired, createdby, dont_email_invoices, credit_review_date, credit_check_status_id) VALUES (1, 'Customer A', 0, 'Tester', 0, '2024-01-01', 1), (2, 'Customer B', 0, 'Tester', 0, '2024-01-01', 1)")
    sql.execute("INSERT INTO sal.company_branches (branch_id, name, address, phone, expired, cmpny_company_id, createdby, branch_view_id) VALUES (10, 'A current', 'A', '1', 0, 1, 'Tester', 10), (11, 'A old', 'A', '1', 1, 1, 'Tester', 10), (20, 'B current', 'B', '2', 0, 2, 'Tester', 20)")
    sql.execute("INSERT INTO sal.contacts (contact_id, expired, com_branch_id, person_person_id, createdby) VALUES (1, 0, 11, 1, 'Tester'), (2, 0, 20, 2, 'Tester')")
    sql.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (50, '2024-01-01', 1, 1)")
    sql.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (100001, 50), (100002, 50)")
    sql.execute("INSERT INTO sal.jobissue (jobissue_id, com_branch_id, date_logged_in, logged_in_by, inspected_by, issue_number, number_of_samples_expected, report_due, job_job_id) VALUES (51, 10, '2024-01-02', 'Tester', 'Tester', 1, 2, '2024-01-04', 100001), (52, 20, '2024-01-03', 'Tester', 'Tester', 1, 1, '2024-01-05', 100002)")
    sql.execute("UPDATE sal.jobs SET current_issue = CASE job_id WHEN 100001 THEN 51 ELSE 52 END")
    sql.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Food', 0, 'Tester', '2024-01-01')")
    sql.execute("INSERT INTO sal.trivial_matrix (trivial_id, trivial_name, creator, when_created, expired, matrix_matrix_id, regulatory_trivial) VALUES (5, 'Food', 'Tester', '2024-01-01', 0, 4, 0)")
    sql.execute("INSERT INTO sal.extraction_techniques (extraction_id, full_name, short_name, expired, who_created, when_created) VALUES (6, 'Extraction', 'E', 0, 'Tester', '2024-01-01')")
    sql.execute("INSERT INTO sal.samples (sample_id, storage, on_hold, expired, sample_number, trivialmat_trivial_id) VALUES (21, 1, 0, 0, 1, 5), (22, 1, 0, 0, 2, 5), (23, 1, 0, 0, 1, 5)")
    sql.execute("INSERT INTO sal.sample_issue (sample_issue_id, jobissue_jobissue_id, sample_sample_id, expired) VALUES (31, 51, 21, 0), (32, 51, 22, 0), (33, 52, 23, 0)")
    sql.execute("INSERT INTO sal.receipts (recieve_id, received_by, date_received, number_of_items, description_of_items, class_of_item, need_quote) VALUES (70, 'Tester', '2024-01-04', 2, 'Samples', 1, 0)")
    sql.execute("INSERT INTO sal.test_type (test_type_id, test_type_name, expired, whocreated, whencreated) VALUES (1, 'Test', 0, 'Tester', '2024-01-01')")
    sql.execute("INSERT INTO sal.accreditation (accreditation_id, accreditation_name, expired, description, reportcode) VALUES (7, 'UKAS', 0, 'Accredited', 'U')")
    sql.execute("INSERT INTO sal.techniques (techniqueid, technique_name, short_technique_name, expired, who_created, when_created) VALUES (8, 'Method', 'M', 0, 'Tester', '2024-01-01')")
    sql.execute("INSERT INTO sal.testnames (testname_id, short_test_name, expired, full_test_name, phonetic_name, personnel, testname_date, preferred, test_type_test_type_id) VALUES (9, 'Listeria', 0, 'Listeria Enumeration', 'L', 'Tester', '2024-01-01', 1, 1)")
    sql.execute("INSERT INTO sal.tests (test_id, expired, matrix_matrix_id, accredited_accreditation_id, technique_techniqueid, for_validation, default_lod, lod_is_changeable, significant_figures, maximum_decimal_places) VALUES (12, 0, 4, 7, 8, 0, 2, 1, 4, 2)")
    sql.execute("INSERT INTO sal.tests_and_names (test_and_name_id, expired, test_test_id, testname_testname_id, limit_of_reporting) VALUES (13, 0, 12, 9, 3)")
    sql.execute("INSERT INTO sal.aliquots (aliquiot_id, name, sample_sample_id, extraction_extraction_id, initial_quantity, initial_units, aliquot_date, actioner) VALUES (41, 'A', 21, 6, 1, 1, '2024-01-01', 'Tester'), (42, 'B', 22, 6, 1, 1, '2024-01-01', 'Tester'), (43, 'C', 23, 6, 1, 1, '2024-01-01', 'Tester')")
    sql.execute("INSERT INTO sal.tests_on_aliquot (test_on_sample_id, extract_aliquiot_id, testnname_test_and_name_id, price, expired) VALUES (61, 41, 13, 0, 0), (62, 42, 13, 0, 0), (63, 43, 13, 0, 0)")
    sql.execute("INSERT INTO sal.testresults (test_result_id, date_of_test, analyst, result_value, state_of_result, extractest_test_on_sample_id, not_detected, reported_lod) VALUES (81, '2024-01-03', 'Tester', 9, 2, 61, 0, 0.5), (82, '2024-01-03', 'Tester', 12, 2, 62, 0, NULL), (83, '2024-01-03', 'Tester', 99, 2, 63, 0, NULL), (84, '2024-01-03', 'Tester', 999, 3, 61, 0, NULL)")
    sql.execute("INSERT INTO sal_client.product_names (id, name, company_id) VALUES (101, 'Cheese Product', 1), (102, 'Other Product', 2)")
    sql.execute("INSERT INTO sal_client.products (id, name, product_name_id) VALUES (111, 'Micro Template', 101), (112, 'Other Template', 102)")
    sql.execute("INSERT INTO sal_client.test_schedules (id, name) VALUES (121, 'Weekly')")
    sql.execute("INSERT INTO sal_client.trigger_sets (id, company_id, name) VALUES (131, 1, 'Limits'), (132, 2, 'Limits')")
    sql.execute("INSERT INTO sal_client.trigger_values (id, trigger_set_id, testname_id, matrix_id, min, max, warning, expired) VALUES (141, 131, 9, 4, 1, 10, 8, 0), (142, 132, 9, 4, 1, 10, 8, 0)")
    sql.execute(%(INSERT INTO sal_client.registered_samples (id, "Job_id", sample_id, receipt_id, contact_id, product_id, product_name_id, test_schedule_id, trigger_set_id, created_at, date_of_test, price) VALUES (201, 100001, 21, 70, 1, 111, 101, 121, 131, '2024-01-01', '2024-01-03', 12.5), (202, 100001, 22, 70, 1, 111, 101, 121, 131, '2024-02-01', '2024-02-03', 20), (203, 100002, 23, 70, 2, 112, 102, 121, 132, '2024-01-01', '2024-01-03', 30)))
    sql.execute("INSERT INTO sal.barcodefield (barcodefield_id, name, barcode, expired, editable) VALUES (7, 'Batch', 'B', 0, 1)")
    sql.execute("INSERT INTO sal_client.product_barcodefield_types (id, name) VALUES (10001, 'Drop down menu')")
    sql.execute("INSERT INTO sal_client.product_barcodefields (id, barcode_field_id, product_barcodefield_type_id) VALUES (151, 7, 10001)")
    sql.execute("INSERT INTO sal_client.attribute_options (id, name, product_barcodefield_id) VALUES (161, '<Lot A>', 151)")
    sql.execute("INSERT INTO sal_client.registered_sample_attributes (id, registered_sample_id, attribute_option_id, product_barcodefield_id) VALUES (171, 201, 161, 151)")
    sql.execute("INSERT INTO sal.caveat (caveat_id, description, expired, createdby, whencreated, short_description) VALUES (1, 'Check sample', 0, 'Tester', '2024-01-01', 'Check')")
    sql.execute("INSERT INTO sal.caveattoresult (caveattoresult_id, testresult_testresult_id, caveat_caveat_id, expired, whencreated) VALUES (1, 81, 1, 0, '2024-01-01')")
    sql.execute("INSERT INTO sal.report (report_id, who, whencreated, jobissue_jobissue_id, jsn_state_id) VALUES (1, 'Tester', '2024-01-01', 51, 14)")
  end

  test "search displays customer scoped source data, results, caveats and report counts" do
    get results_customer_path(@customer)
    assert_response :success
    assert_select "h2", text: "Registered sample 201"
    assert_select "h2", text: "Registered sample 202"
    assert_select "h2", text: "Registered sample 203", count: 0
    assert_match "Cheese Product", response.body
    assert_match "Micro Template", response.body
    assert_match "&lt;Lot A&gt;", response.body
    assert_match "Listeria Enumeration", response.body
    assert_match "Recorded numeric value: 9.0", response.body
    assert_match "Warning", response.body
    assert_match "Exceeded", response.body
    assert_match "Check sample", response.body
    assert_match "Reviewed", response.body
    assert_no_match "999", response.body
  end

  test "filters by branch, dates, test, product, template and option attributes" do
    get results_customer_path(@customer), params: {
      branch: "10", date_type: "registered", from_date: "2024-01-01", to_date: "2024-01-01",
      test_name: "listeria", product_name: "cheese product", testing_template: "micro",
      attribute_filters: { "7" => "lot a" }
    }
    assert_response :success
    assert_select "h2", text: "Registered sample 201"
    assert_select "h2", text: "Registered sample 202", count: 0
    get results_customer_path(@customer), params: { branch: "20" }
    assert_select "h2", text: /Registered sample/, count: 0
    get results_customer_path(@customer), params: { product_name: "%" }
    assert_select "h2", text: /Registered sample/, count: 0
  end

  test "result filters and job number override use the legacy search semantics" do
    get results_customer_path(@customer), params: { result_type: "exceeded" }
    assert_select "h2", text: "Registered sample 201", count: 0
    assert_select "h2", text: "Registered sample 202"
    get results_customer_path(@customer), params: { result_type: "warnings" }
    assert_select "h2", text: /Registered sample/, count: 2
    get results_customer_path(@customer), params: {
      job_number: "100001", from_date: "2020-01-01", to_date: "2020-01-02"
    }
    assert_select "h2", text: /Registered sample/, count: 2
  end

  test "invalid ranges are reported instead of returning misleading matches" do
    get results_customer_path(@customer), params: { from_date: "2024-03-01", to_date: "2024-01-01" }
    assert_response :success
    assert_select '[role="alert"]', /must not precede/
    assert_select "h2", text: /Registered sample/, count: 0
  end

  test "malformed filters are rejected rather than silently discarded" do
    get results_customer_path(@customer), params: { job_number: [ "100001" ] }
    assert_response :bad_request
    get results_customer_path(@customer), params: { attribute_filters: { "7" => [ "Lot A" ] } }
    assert_response :bad_request
  end

  test "invoice date requires a job and both receipt and testing dates" do
    sql = ActiveRecord::Base.connection
    sql.execute(%(INSERT INTO sal_client.registered_samples (id, "Job_id", contact_id, receipt_id, date_of_test, created_at) VALUES (204, NULL, 1, 70, '2024-01-03', '2024-01-01'), (205, 100001, 1, NULL, '2024-01-03', '2024-01-01')))
    get results_customer_path(@customer), params: { date_type: "invoice", from_date: "2024-01-01", to_date: "2024-01-31" }
    assert_response :success
    assert_select "h2", text: "Registered sample 201"
    assert_select "h2", text: "Registered sample 204", count: 0
    assert_select "h2", text: "Registered sample 205", count: 0
  end

  test "pagination keeps customer scoping" do
    ActiveRecord::Base.connection.execute("INSERT INTO sal_client.registered_samples (id, contact_id, created_at) SELECT n, 1, '2024-03-01' FROM generate_series(300, 323) n")
    get results_customer_path(@customer)
    assert_select "h2", text: /Registered sample/, count: 25
    get results_customer_path(@customer), params: { page: "2" }
    assert_select "h2", text: /Registered sample/, count: 1
    assert_select "h2", text: "Registered sample 203", count: 0
  end

  test "caveats on historical tests remain visible" do
    sql = ActiveRecord::Base.connection
    sql.execute("INSERT INTO sal.tests_on_aliquot (test_on_sample_id, extract_aliquiot_id, testnname_test_and_name_id, price, expired) VALUES (64, 41, 13, 0, 1)")
    sql.execute("INSERT INTO sal.testresults (test_result_id, date_of_test, analyst, result_value, state_of_result, extractest_test_on_sample_id) VALUES (85, '2024-01-03', 'Tester', 5, 2, 64)")
    sql.execute("INSERT INTO sal.caveattoresult (caveattoresult_id, testresult_testresult_id, caveat_caveat_id, expired, whencreated) VALUES (2, 85, 1, 0, '2024-01-01')")
    get results_customer_path(@customer)
    assert_match "Listeria Enumeration (historical test): Check sample", response.body
  end

  test "related retests remain customer scoped and limited to imported samples" do
    sql = ActiveRecord::Base.connection
    sql.execute("UPDATE sal_client.registered_samples SET retest_id = 201, testing_type_id = CASE id WHEN 201 THEN 10000 ELSE 10001 END WHERE id IN (201, 202, 203)")
    get results_customer_path(@customer), params: { retest_id: "201" }
    assert_response :success
    assert_select "h2", text: "Registered sample 201"
    assert_select "h2", text: "Registered sample 202"
    assert_select "h2", text: "Registered sample 203", count: 0
    assert_match "This sample has been retested", response.body
    assert_match "This sample is a retest", response.body
  end

  test "result trends use quote ownership and SAL samples rather than registration ownership" do
    setup_trend_data
    get result_trends_customer_path(@customer), params: {
      search: "1", job_reference: "dried", extra_details: "1", statistics: "1", show_non_detects: "1"
    }
    assert_response :success
    assert_select "body.result-trends-page"
    assert_select "table.trends-table", count: 1
    assert_select '.trends-scroll[role="region"][tabindex="0"][aria-label] table.trends-table--horizontal.trends-table--expanded'
    assert_select "table.trends-table--horizontal tr.trends-sticky-row", count: 3
    assert_select "tr.trends-sticky-row th.trends-fixed-group", text: "Customer sample reference"
    assert_select "tr.trends-sticky-row th.trends-fixed-primary", text: "Determinand"
    assert_select "table.trends-table--horizontal td.trends-fixed-extra-0"
    assert_select "table.trends-table--horizontal td.trends-fixed-stat-2"
    assert_select "table.trends-table--horizontal col.trends-sample[span='2']"
    assert_select "table.trends-table th", text: "Customer sample reference"
    assert_select "table.trends-table th", text: "Accreditation"
    assert_select "table.trends-table th", text: "Lot"
    assert_match "&lt;Lot A&gt;", response.body
    assert_match "Listeria Enumeration", response.body
    assert_match "&lt;0.5", response.body
    assert_match "10.50", response.body
    assert_match "UKAS", response.body
    assert_no_match "999", response.body
    assert_no_match "99.00", response.body
    assert_match "3 visible result(s) from 3 matching result(s)", response.body
  end

  test "result trends filter source sample attributes, references and logged-in dates" do
    setup_trend_data
    get result_trends_customer_path(@customer), params: {
      search: "1", job_reference: "wrong; dried", attribute_filters: { "8" => "lot a" },
      from_date: "2024-01-02", to_date: "2024-01-02"
    }
    assert_response :success
    assert_match "1 visible result(s) from 2 matching result(s)", response.body
    assert_match "100001 001", response.body
    assert_no_match "100001 002", response.body

    get result_trends_customer_path(@customer), params: { search: "1", job_reference: "%" }
    assert_match "0 visible result(s) from 0 matching result(s)", response.body
    get result_trends_customer_path(@customer), params: { search: "1", job_reference: ";;;" }
    assert_select '[role="alert"]', /Enter a job/
    get result_trends_customer_path(@customer), params: { search: "1", from_date: "bad", to_date: "2024-01-02" }
    assert_select '[role="alert"]'
    assert_select "table.trends-table", count: 0
    get result_trends_customer_path(@customer), params: { search: "1", job_reference: [ "dried" ] }
    assert_response :bad_request
    get result_trends_customer_path(@customer), params: { search: "1", job_reference: "dried", show_non_detects: [ "1" ] }
    assert_response :bad_request
  end

  test "result trends include a laboratory sample with no online registration" do
    setup_trend_data
    sql = ActiveRecord::Base.connection
    sql.execute("DELETE FROM sal_client.registered_sample_attributes WHERE registered_sample_id = 201")
    sql.execute("DELETE FROM sal_client.registered_samples WHERE id = 201")
    get result_trends_customer_path(@customer), params: { search: "1", job_reference: "dried" }
    assert_response :success
    assert_match "100001 001", response.body
    assert_match "2 visible result(s) from 3 matching result(s)", response.body
  end

  test "vertical crosstab and CSV retain result values and neutralize spreadsheet formulas" do
    setup_trend_data
    ActiveRecord::Base.connection.execute("UPDATE sal.samples SET customer_ref = '=2+3' WHERE sample_id = 21")
    filters = { search: "1", job_reference: "dried", report_style: "vertical", statistics: "1", show_non_detects: "1" }
    get result_trends_customer_path(@customer), params: filters
    assert_response :success
    assert_select '.trends-scroll[role="region"][tabindex="0"][aria-label] table.trends-table--vertical'
    assert_select "table.trends-table--vertical tr.trends-sticky-row", count: 1
    assert_select "table.trends-table--vertical col.trends-vertical-label"
    assert_match "&lt;0.5", response.body

    get result_trends_customer_path(@customer), params: filters.merge(export: "csv")
    assert_response :success
    assert_match "text/csv", response.media_type
    rows = CSV.parse(response.body)
    assert(rows.any? { |row| row.include?("'=2+3") })
    assert(rows.any? { |row| row.any? { |value| value&.include?("<0.5") } })
    assert(rows.any? { |row| row.include?("Listeria Enumeration") })
  end

  test "result trends hide non-detects by default without losing samples or aggregate counts" do
    setup_trend_data
    sql = ActiveRecord::Base.connection
    sql.execute("UPDATE sal.testresults SET not_detected = 1 WHERE test_result_id = 82")
    sql.execute("INSERT INTO sal.testresults (test_result_id, date_of_test, analyst, result_value, state_of_result, extractest_test_on_sample_id, not_detected, reported_lod) VALUES (87, '2024-01-03', 'Tester', 0.4, 2, 61, 0, 0.5), (88, '2024-01-03', 'Tester', 0.5, 2, 61, 0, 0.5), (89, '2024-01-03', 'Tester', NULL, 2, 61, NULL, 0.5)")
    sql.execute("INSERT INTO sal.testnames (testname_id, short_test_name, expired, full_test_name, phonetic_name, personnel, testname_date, preferred, test_type_test_type_id) VALUES (10, 'Hidden', 0, 'Invisible Analyte', 'H', 'Tester', '2024-01-01', 1, 1)")
    sql.execute("INSERT INTO sal.tests (test_id, expired, matrix_matrix_id, accredited_accreditation_id, technique_techniqueid, for_validation, lod_is_changeable, default_lod_units_top, default_lod_units_bottom) VALUES (14, 0, 4, 7, 8, 0, 0, 1, 2)")
    sql.execute("INSERT INTO sal.tests_and_names (test_and_name_id, expired, test_test_id, testname_testname_id) VALUES (15, 0, 14, 10)")
    sql.execute("INSERT INTO sal.tests_on_aliquot (test_on_sample_id, extract_aliquiot_id, testnname_test_and_name_id, price, expired, state_name_local) VALUES (64, 42, 15, 0, 0, 1)")
    sql.execute("INSERT INTO sal.testresults (test_result_id, date_of_test, analyst, result_value, state_of_result, extractest_test_on_sample_id, not_detected) VALUES (90, '2024-01-03', 'Tester', 10, 2, 64, 1)")
    filters = { search: "1", job_reference: "dried", statistics: "1" }

    get result_trends_customer_path(@customer), params: filters
    assert_response :success
    assert_select "input#show_non_detects:not([checked])"
    assert_match "3 visible result(s) from 7 matching result(s)", response.body
    assert_no_match "100001 002", response.body
    assert_no_match "Invisible Analyte", response.body
    assert_select "table.trends-table .trends-result-value", text: "<0.5"
    assert_select "table.trends-table tr", text: /Listeria Enumeration/ do
      assert_select "td", text: "6"
      assert_select "td", text: "2"
      assert_select "td", text: "0.50"
    end

    get result_trends_customer_path(@customer), params: filters.merge(show_non_detects: "1")
    assert_select "input#show_non_detects[checked]"
    assert_match "7 visible result(s) from 7 matching result(s)", response.body
    assert_match "100001 002", response.body
    assert_select "table.trends-table td .trends-empty", text: "-"
    assert_match "Invisible Analyte", response.body
    assert_match "N.D.", response.body
    assert_match "&lt;0.5", response.body

    get result_trends_customer_path(@customer), params: filters.merge(report_style: "vertical", export: "csv")
    csv = CSV.parse(response.body)
    refute(csv.flatten.any? { |value| value&.include?("Invisible Analyte") })
    assert(csv.flatten.any? { |value| value&.include?("<0.5") })
    refute(csv.flatten.include?("100001 002"))

    get result_trends_customer_path(@customer), params: filters.merge(report_style: "vertical", export: "csv", show_non_detects: "1")
    csv = CSV.parse(response.body)
    assert(csv.flatten.include?("Invisible Analyte"))
    assert(csv.flatten.any? { |value| value&.include?("<0.5") })
  end

  test "result trends explain when all matching results are hidden" do
    setup_trend_data
    ActiveRecord::Base.connection.execute("UPDATE sal.testresults SET not_detected = 1 WHERE test_result_id IN (81, 82)")
    get result_trends_customer_path(@customer), params: { search: "1", job_reference: "dried" }
    assert_match "0 visible result(s) from 3 matching result(s)", response.body
    assert_match "Try changing the filters or showing non-detects", response.body
    assert_select "table.trends-table", count: 0

    get result_trends_customer_path(@customer), params: { search: "1", job_reference: "dried", show_non_detects: "1" }
    assert_match "3 visible result(s) from 3 matching result(s)", response.body
    assert_select "table.trends-table", count: 1
  end

  test "result trends combine sample and selected customer thresholds in both orientations" do
    setup_trend_data
    sql = ActiveRecord::Base.connection
    sql.execute("INSERT INTO public.result_search_imports (job_id, extracted_at) VALUES (100001, NOW())")
    sql.execute("INSERT INTO public.customer_trigger_imports (company_id, extracted_at) VALUES (1, NOW())")
    sql.execute("UPDATE sal_client.trigger_sets SET expired = 0 WHERE id IN (131, 132)")
    sql.execute("INSERT INTO sal_client.trigger_sets (id, company_id, name, expired) VALUES (150, 1, 'Additional', 0)")
    sql.execute("INSERT INTO sal_client.trigger_values (id, trigger_set_id, testname_id, matrix_id, max, expired, top_unit_id) VALUES (151, 150, 9, 4, 9, 0, 1)")
    filters = { search: "1", job_reference: "dried" }

    get result_trends_customer_path(@customer), params: filters
    assert_select "tr", text: /Listeria Enumeration/ do
      assert_select "td.trends-status-amber", count: 1
      assert_select "td.trends-status-red", count: 1
    end
    assert_select ".trends-status-amber[title*='Limits']"
    assert_select "input#trigger_set_150[value='150']:not([checked])"

    get result_trends_customer_path(@customer), params: filters.merge(trigger_set_ids: [ "150" ])
    assert_select "tr", text: /Listeria Enumeration/ do
      assert_select "td.trends-status-red", count: 2
    end
    assert_select ".trends-status-red[title*='Additional']"
    assert_select "input#trigger_set_150[checked]"

    get result_trends_customer_path(@customer), params: filters.merge(trigger_set_ids: [ "150" ], report_style: "vertical")
    assert_select "table.trends-table--vertical td.trends-status-red", count: 2

    get result_trends_customer_path(@customer), params: filters.merge(trigger_set_ids: [ "132" ])
    assert_select '[role="alert"]', /Invalid customer trigger set selection/
    assert_select "table.trends-table", count: 0
    get result_trends_customer_path(@customer), params: filters.merge(trigger_set_ids: "150")
    assert_response :bad_request

    sql.execute("INSERT INTO sal.testresults (test_result_id, date_of_test, analyst, result_value, state_of_result, extractest_test_on_sample_id, not_detected, reported_lod) VALUES (87, '2024-01-03', 'Tester', 11, 2, 61, 0, 0.5)")
    get result_trends_customer_path(@customer), params: filters
    assert_select "tr", text: /Listeria Enumeration/ do
      assert_select "td.trends-status-red", count: 2
      assert_select "td.trends-status-red[title*='amber']", count: 1
    end
  end

  private

  def setup_trend_data
    sql = ActiveRecord::Base.connection
    sql.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (51, '2024-01-01', 2, 2)")
    sql.execute("UPDATE sal.jobs SET quote_quote_id = 51 WHERE job_id = 100002")
    sql.execute("UPDATE sal.jobissue SET jsn_state_id = 14, project_site = 'Dried product' WHERE jobissue_id IN (51, 52)")
    sql.execute("UPDATE sal.samples SET customer_ref = 'Sample ' || sample_number")
    sql.execute("INSERT INTO sal.tests_on_aliquot_state_names (name_id, name) VALUES (1, 'Ready')")
    sql.execute("UPDATE sal.tests_on_aliquot SET state_name_local = 1")
    sql.execute("INSERT INTO sal.units (units_id, name, multiplier, textname) VALUES (1, 'count', 1, 'cfu'), (2, 'absolute', 1, 'ABSOLUTE')")
    sql.execute("UPDATE sal.tests SET default_lod_units_top = 1, default_lod_units_bottom = 2")
    sql.execute("INSERT INTO sal.testresults (test_result_id, date_of_test, analyst, result_value, state_of_result, extractest_test_on_sample_id, not_detected, reported_lod) VALUES (85, '2024-01-03', 'Tester', 888, 1, 61, 0, NULL), (86, '2024-01-03', 'Tester', 0.1, 0, 61, 1, 0.5)")
    sql.execute("INSERT INTO sal.barcodefield (barcodefield_id, name, barcode, expired, editable, hidden) VALUES (8, 'Lot', 'L', 0, 1, 0)")
    sql.execute("INSERT INTO sal.sampleattribute (sampleattribute_id, barcodefield_barcodefield_id, value, expired, sample_sample_id, locked) VALUES (1, 8, '<Lot A>', 0, 21, 0)")
    sql.execute("INSERT INTO public.results_trends_imports (job_id, extracted_at) VALUES (100001, NOW()), (100002, NOW())")
  end
end
