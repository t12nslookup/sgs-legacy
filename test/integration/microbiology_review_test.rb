require "test_helper"

class MicrobiologyReviewTest < ActionDispatch::IntegrationTest
  setup do
    @job = JobSnapshot.create!(id: 1, job_id: 123, issue_number: 1, extracted_at: Time.current)
    sql = ActiveRecord::Base.connection
    sql.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (50, '2024-01-01', 2, 3)")
    sql.execute("INSERT INTO sal.attempts (attempt_id, quoter, accessed_time, current_state, quote_quote_id, incremental_quote) VALUES (51, 'Tester', '2024-01-01', 1, 50, 0)")
    sql.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (123, 50)")
    sql.execute("INSERT INTO sal.jobissue (jobissue_id, com_branch_id, date_logged_in, logged_in_by, inspected_by, issue_number, number_of_samples_expected, report_due, job_job_id) VALUES (1, 2, '2024-01-01', 'Tester', 'Tester', 1, 3, '2024-01-04', 123)")
    sql.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01'), (14, 'Soil', 0, 'Tester', '2024-01-01')")
    sql.execute("INSERT INTO sal.trivial_matrix (trivial_id, trivial_name, creator, when_created, expired, matrix_matrix_id, regulatory_trivial) VALUES (5, 'Tap water', 'Tester', '2024-01-01', 0, 4, 0), (15, 'Soil', 'Tester', '2024-01-01', 0, 14, 0)")
    sql.execute("INSERT INTO sal.samples (sample_id, storage, customer_ref, condition_of_sample, on_hold, expired, sample_number, trivialmat_trivial_id) VALUES (20, 1, 'Parent', 'Chilled', 0, 0, 1, 5), (24, 1, 'Soil sample', 'Chilled', 0, 0, 4, 15)")
    sql.execute("INSERT INTO sal.samples (sample_id, storage, customer_ref, on_hold, expired, sample_number, trivialmat_trivial_id, sample_sample_id, leachate_parent) VALUES (21, 1, '<child>', 0, 0, 2, 5, 20, NULL), (22, 1, 'Leachate', 0, 0, 3, 5, NULL, 20), (23, 1, 'Expired', 0, 1, 5, 5, NULL, NULL)")
    sql.execute("UPDATE sal.samples SET customer_location = 'Point A' WHERE sample_id = 22")
    sql.execute("INSERT INTO sal.sample_issue (sample_issue_id, jobissue_jobissue_id, sample_sample_id, expired) VALUES (1, 1, 20, 0), (2, 1, 21, 0), (3, 1, 22, 0), (4, 1, 23, 0), (5, 1, 24, 0)")
    sql.execute("INSERT INTO sal.test_on_sample_type (type_id, type_name) VALUES (1, 'Manual'), (2, 'Automatic')")
    sql.execute("INSERT INTO sal.accreditation (accreditation_id, accreditation_name, expired, description, reportcode) VALUES (5, 'UKAS', 0, 'Accredited', 'U')")
    sql.execute("INSERT INTO sal.techniques (techniqueid, technique_name, short_technique_name, expired, who_created, when_created) VALUES (6, 'Method', 'M', 0, 'Tester', '2024-01-01')")
    sql.execute("INSERT INTO sal.testnames (testname_id, short_test_name, expired, full_test_name, phonetic_name, personnel, testname_date, preferred) VALUES (7, 'E coli', 0, 'E coli', 'E', 'Tester', '2024-01-01', 1), (8, 'Group', 0, 'Group Placeholder', 'G', 'Tester', '2024-01-01', 1), (9, 'Automatic only', 0, 'Automatic only', 'A', 'Tester', '2024-01-01', 1), (10, 'Soil test', 0, 'Soil test', 'S', 'Tester', '2024-01-01', 1)")
    sql.execute("INSERT INTO sal.tests (test_id, expired, matrix_matrix_id, accredited_accreditation_id, technique_techniqueid, for_validation) VALUES (11, 0, 4, 5, 6, 0), (12, 0, 14, 5, 6, 0)")
    sql.execute("INSERT INTO sal.tests_and_names (test_and_name_id, expired, test_test_id, testname_testname_id) VALUES (30, 0, 11, 7), (31, 0, 11, 8), (32, 0, 11, 9), (33, 0, 12, 10)")
    sql.execute("INSERT INTO sal.quotegroup (quotegroup_id, group_name, attempt_attempt_id, matrix_matrix_id, sort_order, created_by) VALUES (35, 'Micro group', 51, 4, 1, 1)")
    sql.execute("INSERT INTO sal.quote_items (item_id, quote_price, expired, attempt_attempt_id, testnname_test_and_name_id, quotegroup_quotegroup_id, hidden) VALUES (40, 0, 0, 51, 30, NULL, 0), (41, 0, 0, 51, 31, 35, 0), (42, 0, 0, 51, 32, NULL, 0), (43, 0, 0, 51, 33, NULL, 0)")
    sql.execute("INSERT INTO sal.tests_on_samples (test_on_sample_id, sample_sample_id, expired, quoteitem_item_id, type_type_id) VALUES (1, 20, 0, 40, 1), (2, 21, 0, 40, 2), (3, 20, 0, 41, 2), (4, 20, 0, 42, 2), (5, 20, 1, 43, 1), (6, 24, 0, 43, 1), (7, 22, 0, 40, 1)")
    sql.execute("INSERT INTO sal.barcodefield (barcodefield_id, name, barcode, expired, editable) VALUES (1, 'Batch', 'B', 0, 1), (2, 'Description', 'D', 0, 1), (3, 'Hidden field', 'H', 0, 0)")
    sql.execute("INSERT INTO sal.sampleattribute (sampleattribute_id, barcodefield_barcodefield_id, value, expired, sample_sample_id, locked) VALUES (1, 1, '<batch>', 0, 20, 0), (2, 1, 'other', 0, 20, 0), (3, 3, 'hidden value', 0, 20, 0), (4, 1, 'expired value', 1, 21, 0)")
    sql.execute("INSERT INTO sal.receipts (recieve_id, received_by, date_received, number_of_items, description_of_items, class_of_item, need_quote) VALUES (70, 'tester', '2024-01-01', 3, 'Samples', 1, 0)")
    sql.execute("INSERT INTO sal.receipts_to_jobs (receipt_to_job_id, expired, whoattached, whenattached, job_job_id, receive_recieve_id) VALUES (71, 0, 'Tester', '2024-01-01', 123, 70)")
    sql.execute("INSERT INTO public.micro_review_imports (job_id, extracted_at) VALUES (123, CURRENT_TIMESTAMP)")
  end

  test "matrix uses active source data, manual tests and group placeholders" do
    review = MicrobiologyReview.new(@job.source_issue)
    sample = review.samples.first
    assert_equal [ "Batch" ], review.attributes_for([ sample ]).map(&:name)
    get microbiology_review_job_path(@job)
    assert_response :success
    assert_select "h2", /Water/
    assert_select "td", text: "70"
    assert_select "th", text: /E coli/
    assert_select "th", text: /Micro group/
    assert_select "th", text: /Automatic only/, count: 0
    assert_select "th", text: "Hidden field", count: 0
    assert_select "td", text: "Chilled"
    assert_match "Multiple active values:", response.body
    assert_select "script", count: 0
    assert_match "&lt;batch&gt;", response.body
    assert_match "&lt;child&gt;", response.body
    assert_select "td", text: "Expired", count: 0

    review = MicrobiologyReview.new(@job.source_issue)
    water = review.sections.find { |section| section.matrix.matrix_name == "Water" }
    assert_equal [ "E coli", "Micro group" ], water.tests.map(&:name)
    assert review.matrix_attached?(water.samples.first, water.tests.first)
    assert_not review.matrix_attached?(water.samples.second, water.tests.first)
    assert_equal "Parent", review.customer_reference(water.samples.third)
    assert_equal [ "<child>" ], review.combined_references(water.samples.first)
  end

  test "plate layout includes description fields and only samples attached to the test" do
    get microbiology_review_job_path(@job, style: "plate")
    assert_response :success
    assert_select "h3", /E coli/
    assert_select "th", text: "Description"
    assert_select "th", text: "Result Result"
    assert_select "th", text: "Customer Location"
    assert_select "td", text: "Leachate"
    assert_select "td", text: "Point A"
    assert_match "Multiple active values:", response.body
    review = MicrobiologyReview.new(@job.source_issue)
    test = review.sections.find { |section| section.matrix.matrix_name == "Water" }.tests.first
    assert_equal([ 1, 2, 3 ], review.plate_samples(test).map { |sample| sample.sample_number.to_i })
  end

  test "missing import checkpoint is shown rather than an empty review" do
    ActiveRecord::Base.connection.execute("DELETE FROM public.micro_review_imports WHERE job_id = 123")
    get microbiology_review_job_path(@job)
    assert_response :success
    assert_select ".notice", /import checkpoint are unavailable/
    assert_select "th", text: "Result Result", count: 0
  end
end
