require "test_helper"

class QuotesTest < ActionDispatch::IntegrationTest
  setup do
    @quote = QuoteSnapshot.create!(
      id: 100, quote_id: 50, issue_number: 2, client_company: "Example Company",
      client_contact: "<script>alert(1)</script>", issued_at: Time.utc(2024, 1, 2),
      top_text: "<strong>Welcome</strong><script>alert(2)</script>",
      extracted_at: Time.current
    )
    group = @quote.quote_groups.create!(id: 20, matrix_id: 1, matrix_name: "Water", group_name: "Chemistry")
    group.quote_items.create!(id: 30, analysis: "Lead", technique: "ICP", position: 1)
  end

  test "renders a clearly labelled partial quote and escapes client data" do
    get quote_path(@quote)
    assert_response :success
    assert_select "h1", "QUOTATION - 50-2"
    assert_select ".quote-about", /not the original issued quotation/
    assert_select "dd", text: "Example Company"
    assert_select "dd", text: "<script>alert(1)</script>"
    assert_select "script", count: 0
    assert_select ".quote-text strong", "Welcome"
    assert_select "td.analysis", text: "Lead"
    assert_select "td", text: "ICP"
  end

  test "only exposes read-only quote routes" do
    get quotes_path
    assert_response :success
    assert_select "a", text: "Quotation 50-2"
    assert_raises(ActionController::RoutingError) do
      Rails.application.routes.recognize_path("/quotes/100", method: :delete)
    end
  end

  test "shows imported LOD and units safely and warns when details were not imported" do
    get quote_path(@quote)
    assert_select ".notice", /LOD and units have not been imported/
    assert_select ".notice", /accreditation has not been imported/
    assert_select ".notice", /Source test definitions are unavailable/
    assert_select ".notice", /Source quote issue is unavailable/

    @quote.update!(analysis_details_imported: true, accreditation_imported: true)
    @quote.quote_groups.first.quote_items.first.update!(
      lod: "0.025", significant_figures: 2, maximum_decimal_places: 3,
      units_top_id: 1, units_top_name: "mg<script>alert(1)</script>",
      units_bottom_id: 2, units_bottom_name: "kg", accreditation_reportcode: "U", subcontract_reportcode: "S"
    )
    get quote_path(@quote)
    assert_select ".notice", { text: /LOD and units have not been imported/, count: 0 }
    assert_select "td", text: "0.025"
    assert_select "td", text: /mg.*\/kg/
    assert_select "td", text: "US"
    assert_select "script", count: 0
  end

  test "uses source issue text and date when available" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (50, '2024-01-01', 2, 3)")
    connection.execute("INSERT INTO sal.attempts (attempt_id, quoter, accessed_time, current_state, quote_quote_id, incremental_quote, top_text, bottom_text) VALUES (#{@quote.id.to_i}, 'Tester', '2024-02-04', 1, 50, 0, 'Source introduction', 'Source closing')")
    @quote.update!(top_text: "Old snapshot introduction", bottom_text: "Old snapshot closing")

    get quote_path(@quote)
    assert_response :success
    assert_select ".quote-text", text: "Source introduction"
    assert_select ".quote-text", text: "Source closing"
    assert_select "dd", text: "04-FEB-2024"
    assert_select ".notice", text: /Source quote issue is unavailable/, count: 0
  end

  test "quote and job use the source test-and-name definitions for LOD, units and accreditation" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.units (units_id, name, multiplier) VALUES (1, 'default', 1), (2, 'mg', 1), (3, 'kg', 1)")
    connection.execute("INSERT INTO sal.accreditation (accreditation_id, accreditation_name, expired, description, reportcode) VALUES (3, 'UKAS', 0, 'Accredited', 'U')")
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.techniques (techniqueid, technique_name, short_technique_name, expired, who_created, when_created) VALUES (5, 'Method', 'M', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.testnames (testname_id, short_test_name, expired, full_test_name, phonetic_name, personnel, testname_date, preferred) VALUES (6, 'Lead', 0, 'Lead', 'Lead', 'Tester', '2024-01-01', 1)")
    connection.execute("INSERT INTO sal.tests (test_id, expired, matrix_matrix_id, accredited_accreditation_id, technique_techniqueid, for_validation, default_lod, default_lod_units_top, default_lod_units_bottom, significant_figures, maximum_decimal_places) VALUES (7, 0, 4, 3, 5, 0, 9, 1, 3, 2, 3)")
    connection.execute("INSERT INTO sal.tests_and_names (test_and_name_id, expired, test_test_id, testname_testname_id, limit_of_reporting, reporting_units_top) VALUES (8, 1, 7, 6, 0.025, 2)")
    item = @quote.quote_groups.first.quote_items.first
    item.update!(test_and_name_id: 8, lod: 99, units_top_id: 1, units_top_name: "stale",
                 accreditation_reportcode: "X", subcontract_reportcode: "S")
    @quote.update!(analysis_details_imported: true, accreditation_imported: true)

    get quote_path(@quote)
    assert_response :success
    assert_select "td", text: "0.025"
    assert_select "td", text: "mg/kg"
    assert_select "td", text: "US"
    assert_select ".notice", text: /Source test definitions are unavailable/, count: 0

    job = JobSnapshot.create!(id: 20, job_id: 200, issue_number: 1, extracted_at: Time.current,
                              analysis_details_imported: true, accreditation_imported: true)
    sample = job.job_samples.create!(source_sample_id: 21, sample_number: "1")
    sample.job_sample_tests.create!(source_test_id: 22, quote_item_id: 30, analysis: "Lead",
                                    test_and_name_id: 8, lod: 99, accreditation: "stale")
    get job_path(job)
    assert_response :success
    assert_select "td", text: "0.025"
    assert_select "td", text: "mg/kg"
    assert_select "td", text: "UKAS"
    assert_select ".notice", text: /Source test definitions are unavailable/, count: 0

    connection.execute("UPDATE sal.tests_and_names SET limit_of_reporting = NULL, reporting_units_top = NULL, reporting_units_bottom = 2 WHERE test_and_name_id = 8")
    get quote_path(@quote)
    assert_response :success
    assert_select "td", text: "9.0"
    assert_select "td", text: "default/mg"
  end

  test "renders reconstructed group pricing and total" do
    @quote.update!(pricing_imported: true, display_total: 1, currency_string: "&pound;", minimum_invoice: 75)
    group = @quote.quote_groups.first
    group.update!(direct_price: "15.00", quote_as_group: 1, quoteitem_count: 2, expected_no_of_samples: 3)
    group.quote_price_breaks.create!(id: 5, break_level: 3, rate: 10)
    @quote.quote_turnarounds.create!(turnaround_days: 2, surcharge: 25)

    get quote_path(@quote)
    assert_response :success
    assert_match "£13.50", response.body
    assert_match "£40.50", response.body
    assert_select ".quote-total", /40.50/
    assert_match "£75.00", response.body
    assert_match "25.0% surcharge", response.body
    assert_match "£10.13", response.body
  end

  test "uses source prices, breaks and turnarounds only when source structure matches" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (1, 'Water', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.accreditation (accreditation_id, accreditation_name, expired, description, reportcode) VALUES (3, 'UKAS', 0, 'Accredited', 'U')")
    connection.execute("INSERT INTO sal.techniques (techniqueid, technique_name, short_technique_name, expired, who_created, when_created) VALUES (5, 'Method', 'M', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.testnames (testname_id, short_test_name, expired, full_test_name, phonetic_name, personnel, testname_date, preferred) VALUES (6, 'Lead', 0, 'Lead', 'Lead', 'Tester', '2024-01-01', 1)")
    connection.execute("INSERT INTO sal.tests (test_id, expired, matrix_matrix_id, accredited_accreditation_id, technique_techniqueid, for_validation) VALUES (7, 0, 1, 3, 5, 0)")
    connection.execute("INSERT INTO sal.tests_and_names (test_and_name_id, expired, test_test_id, testname_testname_id) VALUES (8, 0, 7, 6)")
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (50, '2024-01-01', 2, 3)")
    connection.execute("INSERT INTO sal.attempts (attempt_id, quoter, accessed_time, current_state, quote_quote_id, incremental_quote, display_total, minimum_invoice) VALUES (100, 'Tester', '2024-01-02', 1, 50, 0, 1, 75)")
    connection.execute("INSERT INTO sal.quotegroup (quotegroup_id, group_name, attempt_attempt_id, matrix_matrix_id, sort_order, created_by, quote_as_group, expected_no_of_samples, quoteitem_count) VALUES (20, 'Chemistry', 100, 1, 0, 2, 1, 2, 2)")
    connection.execute("INSERT INTO sal.quote_items (item_id, quote_price, expired, attempt_attempt_id, position, testnname_test_and_name_id, quotegroup_quotegroup_id, hidden, trigger_level) VALUES (30, 25, 0, 100, 1, 8, 20, 0, NULL), (31, 5, 0, 100, 2, 8, 20, 0, 9)")
    connection.execute("INSERT INTO sal.pricebreak (pricebreak_id, quotegroup_quotegroup_id, expired, breaklevel, rate) VALUES (5, 20, 0, 2, 10)")
    connection.execute("INSERT INTO sal.standard_turn_arounds (std_turn_id, turnaround_days, surcharge, date_created, who_created, expired, default_turnaround) VALUES (40, 2, 25, '2024-01-01', 'Tester', 0, 0)")
    connection.execute("INSERT INTO sal.turn_around (stdturn_std_turn_id, turn_id, expired, attempt_attempt_id) VALUES (40, 41, 0, 100)")
    @quote.update!(pricing_imported: true, display_total: 1, currency_string: "&pound;")
    group = @quote.quote_groups.first
    group.update!(sort_order: 0, direct_price: 99, quote_as_group: 1, quoteitem_count: 2, expected_no_of_samples: 2)
    group.quote_items.first.update!(test_and_name_id: 8, quote_price: 99)

    get quote_path(@quote)
    assert_response :success
    assert_select ".notice", text: /Source pricing could not be used/, count: 0
    assert_match "£27.00", response.body
    assert_select ".quote-total", /£54.00/
    assert_match "£75.00", response.body
    assert_match "25.0% surcharge", response.body

    group.update!(quote_as_group: 0)
    connection.execute("UPDATE sal.quotegroup SET quote_as_group = 0 WHERE quotegroup_id = 20")
    get quote_path(@quote)
    assert_response :success
    assert_match "£22.50", response.body
    assert_select ".quote-total", /£54.00/

    connection.execute("UPDATE sal.quotegroup SET group_name = 'Changed' WHERE quotegroup_id = 20")
    get quote_path(@quote)
    assert_response :success
    assert_select ".notice", /the source groups differ/
    assert_match "£99.00", response.body
    assert_select ".quote-total", /£198.00/

    connection.execute("UPDATE sal.quotegroup SET group_name = 'Chemistry' WHERE quotegroup_id = 20")
    connection.execute("UPDATE sal.quote_items SET expired = 1 WHERE item_id = 30")
    get quote_path(@quote)
    assert_response :success
    assert_select ".notice", /the source analyses differ/
    assert_select ".quote-total", /£198.00/
  end

  test "uses the parent group's rules for subgroup and individual item prices" do
    @quote.update!(pricing_imported: true, display_total: 1, currency_string: "&pound;")
    group = @quote.quote_groups.first
    group.update!(direct_price: 15, quote_as_group: 0, quoteitem_count: 2, expected_no_of_samples: 3)
    group.quote_items.first.update!(quote_price: 15)
    group.quote_price_breaks.create!(id: 5, break_level: 3, rate: 10)
    @quote.quote_groups.create!(id: 21, parent_group_id: group.id, group_name: "Subgroup",
                                direct_price: 5, quoteitem_count: 2, expected_no_of_samples: 2)

    get quote_path(@quote)
    assert_response :success
    assert_match "£13.50", response.body
    assert_select "tr.quote-subgroup", text: /Subgroup.*£5\.00.*£10\.00/m
    assert_select "tr.quote-subgroup + tr.quote-breaks", text: /£4\.50/
    assert_no_match "Subgroup of 20", response.body
    assert_select "details.quote-about", text: /Archive group identifiers/
    assert_select ".quote-total", /54.00/
  end

  test "shows quote history, correspondence and analysis locations from imported source data" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.attempt_labels (attempt_id, quote_quote_id, issue_number) VALUES (90, 49, 1)")
    connection.execute("INSERT INTO sal.attempt_history (history_id, parent_attempt, child_attempt, supercedes) VALUES (1, 90, 100, 1)")
    connection.execute("INSERT INTO sal.correspondence (correspondence_id, created_date, updated_at) VALUES (5, '2024-01-01', '2024-01-01')")
    connection.execute("INSERT INTO sal.attempt_to_correspondence (a2c_id, correspondence_id, attempt_attempt_id) VALUES (1, 5, 100)")
    connection.execute("INSERT INTO sal.correspondence_note (note_id, correspondence_id, creator, created_date, note) VALUES (7, 5, 'TESTER', '2024-01-03 10:00', 'Customer asked for lead <b>added</b>')")
    connection.execute("INSERT INTO sal.subcontracttype (subcontracttype_id, name) VALUES (3, 'Subcontracted')")
    connection.execute("INSERT INTO sal.companies (company_id, name, expired, createdby, dont_email_invoices, credit_review_date, credit_check_status_id) VALUES (8, 'Partner Lab', 0, 'T', 0, '2024-01-01', 1)")
    connection.execute("INSERT INTO sal.company_branches (branch_id, address, phone, expired, cmpny_company_id, createdby, branch_view_id) VALUES (9, '1 Lab Road', '0', 0, 8, 'T', 9)")
    connection.execute("INSERT INTO sal.contacts (contact_id, expired, com_branch_id, person_person_id, createdby) VALUES (10, 0, 9, 1, 'T')")
    connection.execute("INSERT INTO sal.product (product_id, product_description, stock_stock_code, units_on_order, lead_time, unit_price, cntct_contact_id, discontinued, quantity_per_order, standard_order_multiple, created_by) VALUES (11, 'Lead', 1, 0, 0, 0, 10, 0, 1, 1, 1)")
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (50, '2024-01-01', 10, 10)")
    connection.execute("INSERT INTO sal.attempts (attempt_id, quoter, accessed_time, current_state, quote_quote_id, incremental_quote) VALUES (100, 'Tester', '2024-02-04', 1, 50, 0)")
    connection.execute("INSERT INTO sal.quote_items (item_id, attempt_attempt_id, product_product_id, subcontracted, expired, quote_price, hidden) VALUES (30, 100, 11, 3, 0, 1, 0)")

    get quote_path(@quote)
    assert_response :success
    assert_select ".quote-history dt", "This quote supercedes"
    assert_select ".quote-history dd", /Q49-1/
    assert_select ".quote-notes td", /Customer asked for lead added/
    assert_select ".quote-locations td", "Subcontracted"
    assert_select ".quote-locations td", /Partner Lab/
    assert_select ".quote-locations li", "Lead"
  end
end
