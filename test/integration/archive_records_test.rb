require "test_helper"

class ArchiveRecordsTest < ActionDispatch::IntegrationTest
  setup do
    @job = JobSnapshot.create!(id: 1, job_id: 123, issue_number: 2, extracted_at: Time.current)
    sample = @job.job_samples.create!(source_sample_id: 20, sample_number: "1", customer_reference: "<unsafe>")
    sample.job_sample_tests.create!(source_test_id: 30, quote_item_id: 40, analysis: "Lead", technique: "ICP")
    @invoice = InvoiceSnapshot.create!(id: 5, invoice_number: "42", currency_string: "&pound;",
                                      invoiced_value: 10, extracted_at: Time.current)
    @invoice.invoice_snapshot_items.create!(id: 6, quantity: 2, value: "2.345", description: "Lead")
    @invoice.invoice_snapshot_jobs.create!(jobissue_id: 1, job_id: 123, issue_number: 2)
  end

  test "job sheet and contract review show sample information and safe links" do
    get job_path(@job)
    assert_response :success
    assert_select "h1", "Job 123-2"
    assert_select "td", text: "Lead"
    assert_select "script", count: 0
    assert_select "a[href=?]", documents_path(job: 123)
    assert_select ".notice", /Source job issue is unavailable/
    assert_select ".notice", /Source sample records are unavailable/

    get contract_review_job_path(@job)
    assert_response :success
    assert_select ".schedule th", text: "Lead"
    assert_select ".schedule td", text: "x"
    assert_select ".schedule td", text: "<unsafe>"
  end

  test "job and contract review use source issue and unmodified sample depth" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (50, '2024-01-01', 2, 3)")
    connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (123, 50)")
    connection.execute("INSERT INTO sal.jobissue (jobissue_id, com_branch_id, date_logged_in, logged_in_by, inspected_by, issue_number, number_of_samples_expected, report_due, job_job_id, customer_reference, expected_value) VALUES (1, 2, '2024-01-01', 'Tester', 'Tester', 2, 1, '2024-01-04', 123, 'Source job reference', 45)")
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.trivial_matrix (trivial_id, trivial_name, creator, when_created, expired, matrix_matrix_id, regulatory_trivial) VALUES (5, 'Water', 'Tester', '2024-01-01', 0, 4, 0)")
    connection.execute("INSERT INTO sal.samples (sample_id, storage, customer_ref, condition_of_sample, on_hold, expired, sample_number, customer_depth, customer_location, trivialmat_trivial_id) VALUES (20, 1, 'Source sample', 'Chilled', 0, 0, 1, '1.25 - 2m', 'Borehole A', 5)")
    @job.update!(customer_reference: "Old job reference", expected_value: 99)
    @job.job_samples.first.update!(depth: "Old depth")

    get contract_review_job_path(@job)
    assert_response :success
    assert_select ".notice", text: /Source job issue is unavailable/, count: 0
    assert_select ".notice", text: /Source sample records are unavailable/, count: 0
    assert_select "td", text: "Source job reference"
    assert_select ".schedule td", text: "1.25 - 2m"
    assert_select ".schedule td", text: "Source sample"
    assert_select ".schedule td", text: "Chilled"
    assert_match "45.00", response.body

    get job_path(@job)
    assert_response :success
    assert_match "Source sample", response.body
  end

  test "job sheet shows stage, notes, receipts and sample attributes from source tables" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (50, '2024-01-01', 2, 3)")
    connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (123, 50)")
    connection.execute("INSERT INTO sal.jobissue (jobissue_id, com_branch_id, date_logged_in, logged_in_by, inspected_by, issue_number, number_of_samples_expected, report_due, job_job_id, current_state) VALUES (1, 2, '2024-01-01', 'Tester', 'Tester', 2, 1, '2024-01-04', 123, 7)")
    connection.execute("INSERT INTO sal.job_state_names (state_id, state_name, state_group, creator, when_created, expired) VALUES (3, 'Report to be Sent', 'Reporting', 'T', '2024-01-01', 0)")
    connection.execute("INSERT INTO sal.job_state (state_id, current_state, date_of_change, who_changed_it, jobissue_jobissue_id, expired, reason_for_change) VALUES (7, 3, '2024-01-02 10:00', 'JBLOGGS', 1, 0, 'Invoice Printed')")
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.trivial_matrix (trivial_id, trivial_name, creator, when_created, expired, matrix_matrix_id, regulatory_trivial) VALUES (5, 'Water', 'Tester', '2024-01-01', 0, 4, 0)")
    connection.execute("INSERT INTO sal.samples (sample_id, storage, customer_ref, condition_of_sample, on_hold, expired, sample_number, trivialmat_trivial_id) VALUES (20, 1, 'Source sample', 'Chilled', 1, 0, 1, 5)")
    connection.execute("INSERT INTO sal.barcodefield (barcodefield_id, name, barcode, expired, editable) VALUES (9, 'Lot Number', 'LOT', 0, 1)")
    connection.execute("INSERT INTO sal.sampleattribute (sampleattribute_id, barcodefield_barcodefield_id, value, expired, sample_sample_id, locked) VALUES (1, 9, 'L-77', 0, 20, 0)")

    get job_path(@job)
    assert_response :success
    assert_select ".job-state strong", "Report to be Sent"
    assert_select "td", text: /Report to be Sent: Invoice Printed/
    assert_select ".job-sample-table th", "Lot Number"
    assert_select ".job-sample-table td", "L-77"
    assert_select ".job-sample-table td", text: /Chilled/
    assert_select ".job-hold", "On hold"
    assert_select ".job-sample-table td.num", "001"
  end

  test "snapshot depth retains non-numeric text" do
    @job.job_samples.first.update!(depth: "1.25 - 2m")
    get contract_review_job_path(@job)
    assert_response :success
    assert_select ".schedule td", text: "1.25 - 2m"
  end

  test "invoice shows rounded item amounts and labels stored values" do
    get invoice_path(@invoice)
    assert_response :success
    assert_select "h1", "Invoice 42"
    assert_select "td", text: "£2.35"
    assert_select "td", text: "£4.70"
    assert_select "th", text: "Stored invoice value"
    assert_select "a[href=?]", job_path(@job)
    assert_select ".notice", /the source invoice was not imported/
  end

  test "typed invoices show lines, totals, scan status and monthly roll-ups" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id, current_attempt) VALUES (1, '2024-01-01', 2, 3, NULL)")
    connection.execute("INSERT INTO sal.attempts (attempt_id, quoter, accessed_time, current_state, quote_quote_id, incremental_quote, issue_number) VALUES (20, 'Tester', '2024-01-01', 1, 1, 0, 1)")
    connection.execute("UPDATE sal.quotes SET current_attempt = 20 WHERE quote_id = 1")
    connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (10, 1)")
    connection.execute("INSERT INTO sal.jobissue (jobissue_id, com_branch_id, date_logged_in, logged_in_by, inspected_by, issue_number, number_of_samples_expected, report_due, job_job_id) VALUES (1, 2, '2024-01-01', 'Tester', 'Tester', 1, 1, '2024-01-05', 10)")
    connection.execute("INSERT INTO sal.invoice_types (invoice_type_id, name) VALUES (1, 'Invoice'), (3, 'Combined Invoice'), (5, 'Monthly Invoice')")
    connection.execute("INSERT INTO sal.currencies (currency_id, currency_name, currency_string, buy_exchange_rate) VALUES (1, 'pounds', '&pound;', 1)")
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.accreditation (accreditation_id, accreditation_name, expired, description, reportcode) VALUES (5, 'UKAS', 0, 'Accredited', 'U')")
    connection.execute("INSERT INTO sal.techniques (techniqueid, technique_name, short_technique_name, expired, who_created, when_created) VALUES (6, 'Method', 'M', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.testnames (testname_id, short_test_name, expired, full_test_name, phonetic_name, personnel, testname_date, preferred) VALUES (7, 'Lead', 0, 'Lead', 'Lead', 'Tester', '2024-01-01', 1)")
    connection.execute("INSERT INTO sal.tests (test_id, expired, matrix_matrix_id, accredited_accreditation_id, technique_techniqueid, for_validation) VALUES (8, 0, 4, 5, 6, 0)")
    connection.execute("INSERT INTO sal.tests_and_names (test_and_name_id, expired, test_test_id, testname_testname_id) VALUES (9, 0, 8, 7)")
    columns = "invoice_id, actioner, when_invoiced, invoiced_value, invoiced_premium, jsn_state_id, vat_rate, minimum_charge, invoice_currency_id, invtype_invoice_type_id, invoice_number, invoice_prefix"
    connection.execute("INSERT INTO sal.invoices (#{columns}, invoice_invoice_id) VALUES (50, 'Tester', '2024-02-01', 40, 0, 1, 20, 75, 1, 5, 500, NULL, NULL)")
    connection.execute("INSERT INTO sal.invoices (#{columns}, invoice_invoice_id) VALUES (51, 'Tester', '2024-02-01', 40, 4, 1, 20, 0, 1, 3, 501, 'CAM', 50)")
    connection.execute("INSERT INTO sal.invoice_items (invoice_item_id, expired, actioner, when_created, invitem_count, value, testnname_test_and_name_id, invoice_invoice_id) VALUES (60, 0, 'Tester', '2024-02-01', 2, 20, 9, 51)")
    connection.execute("INSERT INTO sal.invoices_to_jobs (invoice_to_job_id, expired, actioner, whencreated, invoice_invoice_id, jobissue_jobissue_id, associated_invoice) VALUES (70, 0, 'Tester', '2024-02-01', 50, 1, 51), (71, 0, 'Tester', '2024-02-01', 51, 1, NULL)")

    get invoice_path(51)
    assert_response :success
    assert_select "h1", "COMBINED INVOICE : CAM-501"
    assert_select ".invoice-flag", /Payment is not required/
    assert_select "td", text: "£20.00"
    assert_select "td", text: "Analysis total"
    assert_select ".job-credit", /No scanned PDF found for invoice 51/
    assert_select "a[href=?]", invoice_path(50)

    get invoice_path(50)
    assert_response :success
    assert_select "h1", "MONTHLY INVOICE : 500"
    assert_select "td", text: "Lead"
    assert_match "£48.00", response.body
    assert_match "CAM-501", response.body
    assert_select "a[href=?]", invoice_path(51)

    get pdf_invoice_path(51)
    assert_response :not_found
  end

  test "invoice uses source values when its active analysis rows match" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.accreditation (accreditation_id, accreditation_name, expired, description, reportcode) VALUES (5, 'UKAS', 0, 'Accredited', 'U')")
    connection.execute("INSERT INTO sal.techniques (techniqueid, technique_name, short_technique_name, expired, who_created, when_created) VALUES (6, 'Method', 'M', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.testnames (testname_id, short_test_name, expired, full_test_name, phonetic_name, personnel, testname_date, preferred) VALUES (7, 'Lead', 0, 'Lead', 'Lead', 'Tester', '2024-01-01', 1)")
    connection.execute("INSERT INTO sal.tests (test_id, expired, matrix_matrix_id, accredited_accreditation_id, technique_techniqueid, for_validation) VALUES (8, 0, 4, 5, 6, 0)")
    connection.execute("INSERT INTO sal.tests_and_names (test_and_name_id, expired, test_test_id, testname_testname_id) VALUES (9, 0, 8, 7)")
    connection.execute("INSERT INTO sal.invoices (invoice_id, actioner, when_invoiced, invoiced_value, invoiced_premium, jsn_state_id, vat_rate) VALUES (5, 'Tester', '2024-02-01', 50, 1, 1, 20)")
    connection.execute("INSERT INTO sal.invoice_items (invoice_item_id, expired, actioner, when_created, invitem_count, value, testnname_test_and_name_id, invoice_invoice_id) VALUES (6, 0, 'Tester', '2024-02-01', 3, 4.555, 9, 5)")

    get invoice_path(@invoice)
    assert_response :success
    assert_select ".notice", text: /Source invoice values could not be used/, count: 0
    assert_select "td", text: "£4.56"
    assert_select "td", text: "£13.68"
    assert_select "td", text: "£50.00"
    assert_select "td", text: "20.0%"

    connection.execute("UPDATE sal.invoice_items SET expired = 1 WHERE invoice_item_id = 6")
    get invoice_path(@invoice)
    assert_response :success
    assert_select ".notice", /the source analysis rows differ/
    assert_select "td", text: "£2.35"
    assert_select "td", text: "£4.70"
    assert_select "td", text: "£10.00"
  end

  test "contract review shows the recorded condition and optional depth and location" do
    @job.job_samples.first.update!(condition: "Chilled", depth: "1.25", location: "Borehole A")
    @job.job_samples.create!(source_sample_id: 21, sample_number: "2")
    get contract_review_job_path(@job)
    assert_response :success
    assert_select ".schedule th", text: "Sample Condition"
    assert_select ".schedule th", text: "Customer Top Depth"
    assert_select ".schedule th", text: "Customer Location"
    assert_select ".schedule td", text: "Chilled"
    assert_select ".schedule td", text: "1.25"
    assert_select ".schedule td", text: "Borehole A"
    assert_select ".schedule tbody tr", count: 2
  end

  test "contract review omits optional columns when no sample has their values" do
    get contract_review_job_path(@job)
    assert_select ".schedule th", text: "Sample Condition"
    assert_select ".schedule th", text: "Customer Top Depth", count: 0
    assert_select ".schedule th", text: "Customer Location", count: 0
  end

  test "shows LODs for samples and components of groups without treating the placeholder as a test" do
    get job_path(@job)
    assert_select ".notice", /LOD and units have not been imported/
    assert_select ".notice", /accreditation has not been imported/

    @job.update!(analysis_details_imported: true, accreditation_imported: true)
    test = @job.job_samples.first.job_sample_tests.first
    test.update!(analysis: "Metals", group_placeholder: true, lod: "9", units_top_id: 1, units_top_name: "mg")
    @job.job_analysis_components.create!(quote_item_id: 40, analysis: "Lead", technique: "ICP",
                                         lod: "0.125", significant_figures: 2, maximum_decimal_places: 3,
                                         units_top_id: 1, units_top_name: "mg",
                                         units_bottom_id: 2, units_bottom_name: "kg", accreditation: "UKAS")
    @job.job_samples.first.job_sample_tests.create!(source_test_id: 31, quote_item_id: 41,
      analysis: "Arsenic", accreditation_id: 5, accreditation: "UKAS")
    get job_path(@job)
    assert_select "h2", "Tests"
    assert_select ".job-tests details summary", "Metals"
    assert_select ".job-components li", text: /Lead.*ICP · 0\.13 · mg\/kg · UKAS/
    assert_select "td", { text: "UKAS", count: 1 }
    assert_select "td", { text: "9.00", count: 0 }
  end
end
