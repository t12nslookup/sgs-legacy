class JobImporter
  include OracleSnapshotReader

  HEADER_SQL = <<~SQL.freeze
    SELECT ji.jobissue_id AS id, ji.job_job_id AS job_id, ji.issue_number,
           j.quote_quote_id AS quote_id, company.name AS client_company,
           report_company.company_id AS customer_id, report_company.name AS customer_name,
           report_branch.branch_id AS customer_branch_id,
           person.name_string AS client_contact, ji.customer_reference,
           ji.customer_purchase_order, ji.project_site, ji.notes,
           ji.date_logged_in, ji.analysis_due, ji.report_due,
           ji.expected_value, ji.expected_premium, currency.currency_string
      FROM sal.jobissue ji
      JOIN sal.jobs j ON j.job_id = ji.job_job_id
      LEFT JOIN sal.quotes q ON q.quote_id = j.quote_quote_id
      LEFT JOIN sal.contacts contact ON contact.contact_id = q.contact_view_id
      LEFT JOIN sal.people person ON person.person_id = contact.person_person_id
      LEFT JOIN sal.company_branches branch ON branch.branch_id = contact.com_branch_id
      LEFT JOIN sal.companies company ON company.company_id = branch.cmpny_company_id
      LEFT JOIN sal.contacts quote_contact ON quote_contact.contact_id = q.cntct_contact_id
      LEFT JOIN sal.company_branches quote_branch ON quote_branch.branch_id = quote_contact.com_branch_id
      LEFT JOIN sal.currencies currency ON currency.currency_id = quote_branch.currency_currency_id
      LEFT JOIN sal.contacts report_contact ON report_contact.contact_id = NVL(j.report_to, q.contact_view_id)
      LEFT JOIN sal.company_branches old_report_branch ON old_report_branch.branch_id = report_contact.com_branch_id
      LEFT JOIN sal.company_branches report_branch ON report_branch.branch_id = old_report_branch.branch_view_id
      LEFT JOIN sal.companies report_company ON report_company.company_id = report_branch.cmpny_company_id
     WHERE ji.jobissue_id = :attempt_id
  SQL

  SAMPLES_SQL = <<~SQL.freeze
    SELECT DISTINCT s.sample_id AS source_sample_id, s.sample_number,
           s.customer_ref AS customer_reference, matrix.matrix_name,
           s.condition_of_sample AS condition, s.customer_location AS location,
           s.customer_depth AS depth, s.on_hold
      FROM sal.sample_issue si
      JOIN sal.samples s ON s.sample_id = si.sample_sample_id
      LEFT JOIN sal.trivial_matrix tm ON tm.trivial_id = s.trivialmat_trivial_id
      LEFT JOIN sal.matrix matrix ON matrix.matrix_id = tm.matrix_matrix_id
     WHERE si.jobissue_jobissue_id = :attempt_id
       AND NVL(si.expired, 0) = 0 AND NVL(s.expired, 0) = 0
  SQL

  TESTS_SQL = <<~SQL.freeze
    SELECT DISTINCT s.sample_id AS source_sample_id, tos.test_on_sample_id AS source_test_id,
           qi.item_id AS quote_item_id,
           CASE WHEN n.full_test_name = 'Group Placeholder' THEN qg.group_name
                ELSE TRIM(tech.prefix || ' ' || n.full_test_name || ' ' || tech.postfix)
           END AS analysis, tech.short_technique_name AS technique, matrix.matrix_name,
           qi.suite_suite_id AS suite_id,
           CASE WHEN n.full_test_name = 'Group Placeholder' THEN 1 ELSE 0 END AS group_placeholder,
           test.accredited_accreditation_id AS accreditation_id,
           accreditation.accreditation_name AS accreditation, accreditation.reportcode AS accreditation_reportcode,
           #{OracleSnapshotReader::TEST_DETAILS_SQL}
      FROM sal.sample_issue si
      JOIN sal.samples s ON s.sample_id = si.sample_sample_id
      JOIN sal.tests_on_samples tos ON tos.sample_sample_id = s.sample_id AND tos.expired = 0
      JOIN sal.quote_items qi ON qi.item_id = tos.quoteitem_item_id
      JOIN sal.tests_and_names tn ON tn.test_and_name_id = qi.testnname_test_and_name_id
      JOIN sal.testnames n ON n.testname_id = tn.testname_testname_id
      JOIN sal.tests test ON test.test_id = tn.test_test_id
      LEFT JOIN sal.techniques tech ON tech.techniqueid = test.technique_techniqueid
      LEFT JOIN sal.matrix matrix ON matrix.matrix_id = test.matrix_matrix_id
      LEFT JOIN sal.quotegroup qg ON qg.quotegroup_id = qi.quotegroup_quotegroup_id
      LEFT JOIN sal.accreditation accreditation ON accreditation.accreditation_id = test.accredited_accreditation_id
      #{OracleSnapshotReader::TEST_UNITS_SQL}
     WHERE si.jobissue_jobissue_id = :attempt_id
       AND NVL(si.expired, 0) = 0 AND NVL(s.expired, 0) = 0
  SQL

  COMPONENTS_SQL = <<~SQL.freeze
    WITH selected_items AS (
      SELECT DISTINCT qi.item_id, qi.quotegroup_quotegroup_id AS group_id,
             qi.suite_suite_id AS suite_id, n.full_test_name
        FROM sal.sample_issue si
        JOIN sal.samples s ON s.sample_id = si.sample_sample_id
        JOIN sal.tests_on_samples tos ON tos.sample_sample_id = s.sample_id AND tos.expired = 0
        JOIN sal.quote_items qi ON qi.item_id = tos.quoteitem_item_id
        JOIN sal.tests_and_names tn ON tn.test_and_name_id = qi.testnname_test_and_name_id
        JOIN sal.testnames n ON n.testname_id = tn.testname_testname_id
       WHERE si.jobissue_jobissue_id = :attempt_id
         AND NVL(si.expired, 0) = 0 AND NVL(s.expired, 0) = 0
    ), group_tree AS (
      SELECT CONNECT_BY_ROOT g.quotegroup_id AS root_group_id, g.quotegroup_id
        FROM sal.quotegroup g
       START WITH g.quotegroup_id IN (
         SELECT group_id FROM selected_items WHERE full_test_name = 'Group Placeholder'
       )
     CONNECT BY NOCYCLE PRIOR g.quotegroup_id = g.parent_quotegroup
            AND PRIOR g.attempt_attempt_id = g.attempt_attempt_id
            AND g.expired IS NULL AND g.sort_order >= 0
    ), component_refs AS (
      SELECT selected.item_id AS quote_item_id, item.item_id AS component_quote_item_id,
             item.testnname_test_and_name_id AS test_and_name_id, 1 AS is_group
        FROM selected_items selected
        JOIN group_tree tree ON tree.root_group_id = selected.group_id
        JOIN sal.quote_items item ON item.quotegroup_quotegroup_id = tree.quotegroup_id
        JOIN sal.subcontracttype subcontract ON subcontract.subcontracttype_id =
             NVL(item.subcontracted, (SELECT subcontracttype_id FROM sal.subcontracttype WHERE name = 'This One'))
       WHERE selected.full_test_name = 'Group Placeholder'
         AND item.expired = 0 AND item.position >= 0 AND item.trigger_level IS NULL
      UNION ALL
      SELECT selected.item_id, NULL, member.testnname_test_and_name_id, 0
        FROM selected_items selected
        JOIN sal.tests_in_suite member ON member.suite_suite_id = selected.suite_id
        JOIN sal.tests_and_names member_tn ON member_tn.test_and_name_id = member.testnname_test_and_name_id
        JOIN sal.tests member_test ON member_test.test_id = member_tn.test_test_id
       WHERE selected.full_test_name <> 'Group Placeholder'
         AND NVL(member.expired, 0) = 0 AND member_test.suite_suite_id IS NULL
      UNION ALL
      SELECT selected.item_id, NULL, nested_member.testnname_test_and_name_id, 0
        FROM selected_items selected
        JOIN sal.tests_in_suite member ON member.suite_suite_id = selected.suite_id
        JOIN sal.tests_and_names member_tn ON member_tn.test_and_name_id = member.testnname_test_and_name_id
        JOIN sal.tests member_test ON member_test.test_id = member_tn.test_test_id
        JOIN sal.tests_in_suite nested_member ON nested_member.suite_suite_id = member_test.suite_suite_id
       WHERE selected.full_test_name <> 'Group Placeholder'
         AND NVL(member.expired, 0) = 0 AND NVL(nested_member.expired, 0) = 0
    )
    SELECT DISTINCT refs.quote_item_id, refs.component_quote_item_id,
           CASE WHEN refs.is_group = 1 THEN TRIM(tech.prefix || ' ' || n.full_test_name || ' ' || tech.postfix)
                ELSE n.full_test_name END AS analysis,
           tech.short_technique_name AS technique, accreditation.accreditation_name AS accreditation,
           test.accredited_accreditation_id AS accreditation_id, accreditation.reportcode AS accreditation_reportcode,
           #{OracleSnapshotReader::TEST_DETAILS_SQL}
      FROM component_refs refs
      JOIN sal.tests_and_names tn ON tn.test_and_name_id = refs.test_and_name_id
      JOIN sal.testnames n ON n.testname_id = tn.testname_testname_id
      JOIN sal.tests test ON test.test_id = tn.test_test_id
      JOIN sal.techniques tech ON tech.techniqueid = test.technique_techniqueid
      JOIN sal.accreditation accreditation ON accreditation.accreditation_id = test.accredited_accreditation_id
      #{OracleSnapshotReader::TEST_UNITS_SQL}
     WHERE refs.is_group = 0 OR n.full_test_name <> 'Group Placeholder'
  SQL

  def initialize(oracle)
    @oracle = oracle
  end

  def import!(jobissue_id)
    @oracle.exec("SET TRANSACTION READ ONLY")
    headers = select_rows(HEADER_SQL, jobissue_id)
    raise "Expected one job issue, found #{headers.length}" unless headers.one?

    samples = select_rows(SAMPLES_SQL, jobissue_id)
    tests = select_rows(TESTS_SQL, jobissue_id)
    components = select_rows(COMPONENTS_SQL, jobissue_id)

    JobSnapshot.transaction do
      save_customer!(headers.first)
      job = JobSnapshot.find_or_initialize_by(id: jobissue_id)
      job.assign_attributes(headers.first.merge("extracted_at" => Time.current, "analysis_details_imported" => true,
                                                 "accreditation_imported" => true))
      job.save!
      JobSampleTest.where(job_sample_id: job.job_samples.select(:id)).delete_all
      job.job_samples.delete_all
      job.job_analysis_components.delete_all
      saved_samples = samples.to_h do |attributes|
        sample = job.job_samples.create!(attributes)
        [ sample.source_sample_id, sample ]
      end
      tests.each do |attributes|
        sample = saved_samples.fetch(attributes.delete("source_sample_id"))
        attributes["group_placeholder"] = attributes.fetch("group_placeholder") == 1
        sample.job_sample_tests.create!(attributes)
      end
      components.each { |attributes| job.job_analysis_components.create!(attributes) }
    end
    [ samples.length, tests.length ]
  ensure
    @oracle.rollback
  end
end
