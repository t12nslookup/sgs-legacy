class QuoteImporter
  include OracleSnapshotReader
  HEADER_SQL = <<~SQL.freeze
    SELECT a.attempt_id AS id, a.quote_quote_id AS quote_id, a.issue_number,
           a.current_state AS source_attempt_state_id, state.current_state AS source_state_code,
           state_name.state_name AS source_state_name, q.current_attempt AS source_current_attempt_id,
           a.accessed_time AS issued_at, a.top_text, a.bottom_text, a.client_reference,
           a.display_total, a.minimum_invoice, a.minimum_sample, currency.currency_string,
           client_company.name AS client_company, client_person.name_string AS client_contact,
           client_company.company_id AS customer_id, client_company.name AS customer_name,
           client_branch.branch_id AS customer_branch_id,
           NVL(client_contact.phone, client_branch.phone) AS client_phone,
           NVL(client_contact.fax, client_branch.fax) AS client_fax,
           quoter_person.name_string AS quoter_name,
           NVL(quoter_contact.phone, quoter_branch.phone) AS quoter_phone,
           NVL(quoter_contact.email, quoter_branch.branch_email) AS quoter_email
      FROM sal.attempts a
      JOIN sal.quotes q ON q.quote_id = a.quote_quote_id
      LEFT JOIN sal.attempt_states state ON state.state_id = a.current_state
      LEFT JOIN sal.attempt_state_names state_name ON state_name.state_id = state.current_state
      JOIN sal.contacts client_contact ON client_contact.contact_id = q.cntct_contact_id
      JOIN sal.people client_person ON client_person.person_id = client_contact.person_person_id
      JOIN sal.company_branches client_branch ON client_branch.branch_id = client_contact.com_branch_id
      JOIN sal.companies client_company ON client_company.company_id = client_branch.cmpny_company_id
      JOIN sal.currencies currency ON currency.currency_id = client_branch.currency_currency_id
      JOIN sal.contacts quoter_contact ON quoter_contact.contact_id = a.cntct_contact_id
      JOIN sal.people quoter_person ON quoter_person.person_id = quoter_contact.person_person_id
      JOIN sal.company_branches quoter_branch ON quoter_branch.branch_id = quoter_contact.com_branch_id
     WHERE a.attempt_id = :attempt_id
  SQL

  DIRECT_PRICES_SQL = <<~SQL.freeze
    SELECT g.quotegroup_id AS id, NVL(SUM(priced.quote_price), 0) AS direct_price
      FROM sal.quotegroup g
      LEFT JOIN (
        SELECT i.quotegroup_quotegroup_id, i.quote_price
          FROM sal.quote_items i
          JOIN sal.quotegroup source_group ON source_group.quotegroup_id = i.quotegroup_quotegroup_id
          JOIN sal.tests_and_names tn ON tn.test_and_name_id = i.testnname_test_and_name_id
          JOIN sal.testnames n ON n.testname_id = tn.testname_testname_id
         WHERE source_group.attempt_attempt_id = :attempt_id
           AND i.expired = 0 AND i.position >= 0
           AND n.full_test_name <> 'Group Placeholder'
      ) priced ON priced.quotegroup_quotegroup_id = g.quotegroup_id
     WHERE g.attempt_attempt_id = :attempt_id
       AND g.expired IS NULL AND g.sort_order >= 0
     GROUP BY g.quotegroup_id
  SQL

  PRICE_BREAKS_SQL = <<~SQL.freeze
    SELECT p.pricebreak_id AS id, p.quotegroup_quotegroup_id AS quote_group_id,
           p.breaklevel AS break_level, p.rate
      FROM sal.pricebreak p
      JOIN sal.quotegroup g ON g.quotegroup_id = p.quotegroup_quotegroup_id
     WHERE g.attempt_attempt_id = :attempt_id
       AND g.expired IS NULL AND g.sort_order >= 0 AND p.expired = 0
  SQL

  TURNAROUNDS_SQL = <<~SQL.freeze
    SELECT standard.turnaround_days, standard.surcharge
      FROM sal.turn_around turnaround
      JOIN sal.standard_turn_arounds standard ON standard.std_turn_id = turnaround.stdturn_std_turn_id
     WHERE turnaround.attempt_attempt_id = :attempt_id AND turnaround.expired = 0
     ORDER BY standard.turnaround_days DESC
  SQL

  GROUPS_SQL = <<~SQL.freeze
    SELECT g.quotegroup_id AS id, g.attempt_attempt_id AS quote_snapshot_id,
           g.parent_quotegroup AS parent_group_id, m.matrix_id, m.matrix_name, g.group_name,
           g.group_comment, g.sort_order, g.expected_no_of_samples,
           g.quote_as_group, g.expand_inline, g.quoteitem_count
      FROM sal.quotegroup g
      LEFT JOIN sal.matrix m ON m.matrix_id = g.matrix_matrix_id
     WHERE g.attempt_attempt_id = :attempt_id
       AND g.expired IS NULL AND g.sort_order >= 0
  SQL

  ITEMS_SQL = <<~SQL.freeze
    SELECT i.item_id AS id, i.quotegroup_quotegroup_id AS quote_group_id,
           TRIM(t.prefix || ' ' || n.full_test_name || ' ' || t.postfix) AS analysis,
           t.short_technique_name AS technique, i.position, i.quote_price,
           test.accredited_accreditation_id AS accreditation_id,
           accreditation.accreditation_name AS accreditation, accreditation.reportcode AS accreditation_reportcode,
           subcontract.subcontracttype_id AS subcontract_type_id, subcontract.reportcode AS subcontract_reportcode,
           #{OracleSnapshotReader::TEST_DETAILS_SQL}
      FROM sal.quote_items i
      JOIN sal.quotegroup g ON g.quotegroup_id = i.quotegroup_quotegroup_id
      JOIN sal.tests_and_names tn ON tn.test_and_name_id = i.testnname_test_and_name_id
      JOIN sal.testnames n ON n.testname_id = tn.testname_testname_id
      JOIN sal.tests test ON test.test_id = tn.test_test_id
      JOIN sal.techniques t ON t.techniqueid = test.technique_techniqueid
      JOIN sal.accreditation accreditation ON accreditation.accreditation_id = test.accredited_accreditation_id
      JOIN sal.prices prices ON prices.priceid = test.price_priceid
      JOIN sal.subcontracttype subcontract ON subcontract.subcontracttype_id =
           NVL(i.subcontracted, (SELECT subcontracttype_id FROM sal.subcontracttype WHERE name = 'This One'))
      #{OracleSnapshotReader::TEST_UNITS_SQL}
     WHERE g.attempt_attempt_id = :attempt_id
       AND g.expired IS NULL AND g.sort_order >= 0
       AND i.expired = 0 AND i.position >= 0 AND i.trigger_level IS NULL
       AND n.full_test_name <> 'Group Placeholder'
  SQL

  def initialize(oracle)
    @oracle = oracle
  end

  def import!(attempt_id)
    @oracle.exec("SET TRANSACTION READ ONLY")
    headers = select_rows(HEADER_SQL, attempt_id)
    raise "Expected one quote attempt, found #{headers.length}" unless headers.one?

    groups = select_rows(GROUPS_SQL, attempt_id)
    items = select_rows(ITEMS_SQL, attempt_id)
    prices = select_rows(DIRECT_PRICES_SQL, attempt_id).index_by { |row| row.fetch("id") }
    breaks = select_rows(PRICE_BREAKS_SQL, attempt_id)
    turnarounds = select_rows(TURNAROUNDS_SQL, attempt_id)
    groups.each { |group| group["direct_price"] = prices.fetch(group.fetch("id")).fetch("direct_price") }

    QuoteSnapshot.transaction do
      save_customer!(headers.first)
      quote = QuoteSnapshot.find_or_initialize_by(id: attempt_id)
      quote.assign_attributes(headers.first.merge("extracted_at" => Time.current, "pricing_imported" => true,
                                                   "analysis_details_imported" => true, "accreditation_imported" => true))
      quote.save!
      QuoteItem.where(quote_group_id: quote.quote_groups.select(:id)).delete_all
      QuotePriceBreak.where(quote_group_id: quote.quote_groups.select(:id)).delete_all
      quote.quote_groups.delete_all
      quote.quote_turnarounds.delete_all
      groups.each { |group| QuoteGroup.create!(group) }
      items.each { |item| QuoteItem.create!(item) }
      breaks.each { |price_break| QuotePriceBreak.create!(price_break) }
      turnarounds.each { |turnaround| quote.quote_turnarounds.create!(turnaround) }
    end
    [ groups.length, items.length ]
  ensure
    @oracle.rollback
  end
end
