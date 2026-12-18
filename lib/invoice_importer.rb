class InvoiceImporter
  include OracleSnapshotReader

  HEADER_SQL = <<~SQL.freeze
    SELECT i.invoice_id AS id, TO_CHAR(i.invoice_number) AS invoice_number,
           i.invoice_prefix, i.invoice_postfix, i.invtype_invoice_type_id AS invoice_type,
           i.when_invoiced, i.invoiced_value, i.invoiced_premium, i.vat_rate,
           i.minimum_charge, currency.currency_string, company.name AS client_company,
           person.name_string AS client_contact, company.company_id AS customer_id,
           company.name AS customer_name, branch.branch_id AS customer_branch_id
      FROM sal.invoices i
      LEFT JOIN sal.currencies currency ON currency.currency_id = i.invoice_currency_id
      LEFT JOIN sal.contacts contact ON contact.contact_id = i.cntct_contact_id
      LEFT JOIN sal.people person ON person.person_id = contact.person_person_id
      LEFT JOIN sal.company_branches branch ON branch.branch_id = contact.com_branch_id
      LEFT JOIN sal.companies company ON company.company_id = branch.cmpny_company_id
     WHERE i.invoice_id = :attempt_id
  SQL

  ITEMS_SQL = <<~SQL.freeze
    SELECT ii.invoice_item_id AS id, ii.invoice_invoice_id AS invoice_snapshot_id,
           ii.invitem_count AS quantity, ii.value,
           CASE WHEN n.full_test_name = 'Group Placeholder' THEN qg.group_name
                ELSE n.full_test_name END AS description,
           matrix.matrix_name, tech.short_technique_name AS technique
      FROM sal.invoice_items ii
      JOIN sal.tests_and_names tn ON tn.test_and_name_id = ii.testnname_test_and_name_id
      JOIN sal.testnames n ON n.testname_id = tn.testname_testname_id
      JOIN sal.tests test ON test.test_id = tn.test_test_id
      JOIN sal.matrix matrix ON matrix.matrix_id = test.matrix_matrix_id
      JOIN sal.techniques tech ON tech.techniqueid = test.technique_techniqueid
      LEFT JOIN sal.quote_items qi ON qi.item_id = ii.quoteitem_item_id
      LEFT JOIN sal.quotegroup qg ON qg.quotegroup_id = qi.quotegroup_quotegroup_id
     WHERE ii.invoice_invoice_id = :attempt_id AND ii.expired = 0
  SQL

  JOBS_SQL = <<~SQL.freeze
    SELECT ji.jobissue_id, ji.job_job_id AS job_id, ji.issue_number
      FROM sal.invoices_to_jobs itj
      JOIN sal.jobissue ji ON ji.jobissue_id = itj.jobissue_jobissue_id
     WHERE itj.invoice_invoice_id = :attempt_id AND itj.expired = 0
  SQL

  def initialize(oracle)
    @oracle = oracle
  end

  def import!(invoice_id)
    @oracle.exec("SET TRANSACTION READ ONLY")
    headers = select_rows(HEADER_SQL, invoice_id)
    raise "Expected one invoice, found #{headers.length}" unless headers.one?

    items = select_rows(ITEMS_SQL, invoice_id)
    jobs = select_rows(JOBS_SQL, invoice_id)
    InvoiceSnapshot.transaction do
      save_customer!(headers.first)
      invoice = InvoiceSnapshot.find_or_initialize_by(id: invoice_id)
      invoice.assign_attributes(headers.first.merge("extracted_at" => Time.current))
      invoice.save!
      invoice.invoice_snapshot_items.delete_all
      invoice.invoice_snapshot_jobs.delete_all
      items.each { |item| InvoiceSnapshotItem.create!(item) }
      jobs.each { |job| invoice.invoice_snapshot_jobs.create!(job) }
    end
    [ items.length, jobs.length ]
  ensure
    @oracle.rollback
  end
end
