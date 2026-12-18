class ResultsTrendsSearch
  include ActiveModel::Model
  include ActiveModel::Attributes

  MAX_RESULTS = 20_000
  MAX_CELLS = 100_000
  FROM = <<~SQL.squish.freeze
    FROM sal.jobs job
    JOIN public.results_trends_imports imported ON imported.job_id = job.job_id
    JOIN sal.jobissue issue ON issue.jobissue_id = job.current_issue
    JOIN sal.quotes quote ON quote.quote_id = job.quote_quote_id
    JOIN sal.contacts contact ON contact.contact_id = quote.contact_view_id
    JOIN sal.company_branches original ON original.branch_id = contact.com_branch_id
    JOIN sal.company_branches branch ON branch.branch_id = original.branch_view_id
    JOIN sal.sample_issue sample_issue ON sample_issue.jobissue_jobissue_id = issue.jobissue_id AND sample_issue.expired = 0
    JOIN sal.samples sample ON sample.sample_id = sample_issue.sample_sample_id AND sample.expired = 0
    JOIN sal.aliquots aliquot ON aliquot.sample_sample_id = sample.sample_id
    JOIN sal.extraction_techniques extraction ON extraction.extraction_id = aliquot.extraction_extraction_id
    JOIN sal.trivial_matrix trivial ON trivial.trivial_id = COALESCE(extraction.to_matrix, sample.trivialmat_trivial_id)
    JOIN sal.tests_on_aliquot toa ON toa.extract_aliquiot_id = aliquot.aliquiot_id AND toa.expired = 0
    JOIN sal.tests_on_aliquot_state_names state ON state.name_id = toa.state_name_local
    JOIN sal.tests_and_names tan ON tan.test_and_name_id = toa.testnname_test_and_name_id
    JOIN sal.tests test ON test.test_id = tan.test_test_id AND test.suite_suite_id IS NULL
    JOIN sal.matrix matrix ON matrix.matrix_id = test.matrix_matrix_id
    JOIN sal.accreditation accreditation ON accreditation.accreditation_id = test.accredited_accreditation_id
    JOIN sal.techniques technique ON technique.techniqueid = test.technique_techniqueid
    JOIN sal.testnames testname ON testname.testname_id = tan.testname_testname_id
    JOIN sal.units top_unit ON top_unit.units_id = COALESCE(tan.reporting_units_top, test.default_lod_units_top)
    JOIN sal.units bottom_unit ON bottom_unit.units_id = COALESCE(tan.reporting_units_bottom, test.default_lod_units_bottom)
    JOIN sal.testresults result ON result.extractest_test_on_sample_id = toa.test_on_sample_id
      AND result.state_of_result IN (0, 2)
    LEFT JOIN sal.testnames indicator ON indicator.testname_id = result.testname_testname_id
  SQL
  SELECT_FIELDS = <<~SQL.squish.freeze
    SELECT DISTINCT job.job_id, sample.sample_id, sample.sample_number, sample.customer_ref, issue.project_site,
      issue.customer_reference, issue.customer_purchase_order, issue.date_logged_in, trivial.trivial_name,
      CASE WHEN extraction.to_matrix IS NULL THEN trivial.trivial_name ELSE extraction.full_name END AS sample_type,
      extraction.short_name AS extraction_technique, matrix.matrix_name, matrix.matrix_id,
      testname.testname_id, testname.short_test_name, testname.full_test_name,
      technique.short_technique_name, accreditation.accreditation_name, test.default_lod,
      test.lod_is_changeable, tan.limit_of_reporting, result.reported_lod,
      result.result_value, result.not_detected, result.test_result_id,
      result.date_of_test, result.state_of_result, indicator.short_test_name AS indicator_name,
      test.significant_figures, test.maximum_decimal_places, top_unit.textname AS top_units,
      bottom_unit.textname AS bottom_units, top_unit.units_id AS top_units_id, bottom_unit.units_id AS bottom_units_id,
      top_unit.base_unit_id AS top_unit_base, bottom_unit.base_unit_id AS bottom_unit_base,
      top_unit.multiplier AS top_unit_multiplier, bottom_unit.multiplier AS bottom_unit_multiplier
  SQL

  attribute :job_reference, :string
  attribute :sample_reference, :string
  attribute :determinand, :string
  attribute :matrix, :string
  attribute :from_date, :string
  attribute :to_date, :string
  attribute :exclude_samples, :string
  attribute :extra_details, :boolean, default: false
  attribute :sort_by_date, :boolean, default: false
  attribute :statistics, :boolean, default: false
  attribute :show_non_detects, :boolean, default: false
  attribute :report_style, :string, default: "horizontal"
  attr_accessor :attribute_filters, :trigger_set_ids
  attr_reader :customer, :tables, :result_count, :matching_result_count, :missing_threshold_job_count

  validates :job_reference, :sample_reference, :determinand, :matrix, :exclude_samples, length: { maximum: 1000 }
  validates :report_style, inclusion: { in: %w[horizontal vertical] }
  validate :validate_search

  def initialize(customer, attributes = {})
    @customer = customer
    @attribute_filters = {}
    @trigger_set_ids = []
    super(attributes)
  end

  def trigger_options
    @trigger_options ||= select_all(<<~SQL, customer.company_id)
      SELECT id, name, colour FROM sal_client.trigger_sets
      WHERE company_id = ? AND expired = 0 AND trigger_set_type_id IS NULL
      ORDER BY name, id
    SQL
  end

  def trigger_data_imported?
    select_all("SELECT company_id FROM public.customer_trigger_imports WHERE company_id = ?", customer.company_id).any?
  end

  def attribute_options
    sql = <<~SQL
      SELECT DISTINCT field.barcodefield_id AS id, field.name
      FROM sal.jobs job
      JOIN public.results_trends_imports imported ON imported.job_id = job.job_id
      JOIN sal.quotes quote ON quote.quote_id = job.quote_quote_id
      JOIN sal.contacts contact ON contact.contact_id = quote.contact_view_id
      JOIN sal.company_branches original ON original.branch_id = contact.com_branch_id
      JOIN sal.company_branches branch ON branch.branch_id = original.branch_view_id
      JOIN sal.sample_issue si ON si.jobissue_jobissue_id = job.current_issue AND si.expired = 0
      JOIN sal.sampleattribute attr ON attr.sample_sample_id = si.sample_sample_id AND attr.expired = 0
      JOIN sal.barcodefield field ON field.barcodefield_id = attr.barcodefield_barcodefield_id
      WHERE branch.cmpny_company_id = ? AND field.hidden = 0 AND field.barcodefield_id != 32
      ORDER BY field.name, field.barcodefield_id
    SQL
    select_all(sql, customer.company_id)
  end

  def search
    return false unless valid?

    clauses = [ "branch.cmpny_company_id = ?", "issue.jsn_state_id IN (14, 15, 17, 16, 18, 19, 25, 26, 24)" ]
    binds = [ customer.company_id ]
    add_text_filter(clauses, binds, job_reference,
                    [ "issue.customer_reference", "issue.project_site", "CAST(job.job_id AS TEXT)", "issue.customer_purchase_order" ])
    add_text_filter(clauses, binds, sample_reference, [ "sample.customer_ref" ])
    add_text_filter(clauses, binds, determinand, %w[testname.short_test_name testname.full_test_name])
    add_text_filter(clauses, binds, matrix, [ "matrix.matrix_name" ])
    if @from && @to
      clauses << "issue.date_logged_in >= ? AND issue.date_logged_in < ?"
      binds.concat([ @from, @to + 1.day ])
    end
    excluded = exclude_samples.to_s.split(";").map(&:strip).reject(&:blank?).map(&:upcase)
    if excluded.any?
      clauses << "UPPER(sample.customer_ref) NOT IN (?)"
      binds << excluded
    end
    attribute_filters.each do |id, value|
      next if value.blank?

      clauses << <<~SQL.squish
        EXISTS (SELECT 1 FROM sal.sampleattribute attr WHERE attr.sample_sample_id = sample.sample_id
          AND attr.barcodefield_barcodefield_id = ? AND attr.value ILIKE ?)
      SQL
      binds.concat([ id.to_i, pattern(value) ])
    end
    rows = select_all("#{SELECT_FIELDS} #{FROM} WHERE #{clauses.join(' AND ')} LIMIT #{MAX_RESULTS + 1}", *binds)
    if rows.size > MAX_RESULTS
      errors.add(:base, "More than #{MAX_RESULTS} results match; narrow the search before displaying them")
      return false
    end
    @matching_result_count = rows.size
    sample_attributes = load_sample_attributes(rows.map { |row| row["sample_id"].to_i }.uniq)
    thresholds = load_thresholds(rows)
    remaining = MAX_CELLS
    @tables = rows.group_by { |row| [ row["matrix_name"], row["sample_type"] ] }.map do |(matrix_name, sample_type), results|
      table = ResultsTrendsTable.new(matrix_name, sample_type, results, sample_attributes, self, thresholds: thresholds, max_cells: remaining)
      remaining -= table.cell_count
      table
    end.reject { |table| table.rows.empty? }.sort_by(&:label)
    @result_count = @tables.sum(&:result_count)
    true
  rescue ResultsTrendsTable::TooManyCells
    errors.add(:base, "The crosstab is too large; narrow the search before displaying it")
    false
  end

  private

  def validate_search
    unless trigger_set_ids.is_a?(Array) && trigger_set_ids.length <= 100 &&
      trigger_set_ids.all? { |id| id.is_a?(String) && id.match?(/\A[1-9][0-9]{0,37}\z/) } &&
      (trigger_set_ids.map(&:to_i) - trigger_options.map { |row| row["id"].to_i }).empty?
      errors.add(:base, "Invalid customer trigger set selection")
    end
    unless attribute_filters.is_a?(Hash) && attribute_filters.all? { |key, value|
      key.to_s.match?(/\A[1-9][0-9]{0,37}\z/) && value.is_a?(String) && value.length <= 240
    }
      errors.add(:base, "Invalid sample attribute filters")
      return
    end
    terms = [ job_reference, sample_reference, determinand, matrix ].flat_map { |value| value.to_s.split(";") }
    if terms.all?(&:blank?) && attribute_filters.values.all?(&:blank?)
      errors.add(:base, "Enter a job, sample, determinand, matrix or sample attribute search")
    end
    return if from_date.blank? && to_date.blank?

    begin
      @from = Date.iso8601(from_date.to_s)
      @to = Date.iso8601(to_date.to_s)
      errors.add(:to_date, "must not precede the start date") if @to < @from
    rescue Date::Error
      errors.add(:base, "Enter both dates in YYYY-MM-DD format")
    end
  end

  def add_text_filter(clauses, binds, value, columns)
    terms = value.to_s.split(";").map(&:strip).reject(&:blank?)
    return if terms.empty?

    clauses << "(#{terms.flat_map { columns.map { |column| "#{column} ILIKE ?" } }.join(' OR ')})"
    terms.each { |term| columns.each { binds << pattern(term) } }
  end

  def pattern(value)
    "%#{ActiveRecord::Base.sanitize_sql_like(value)}%"
  end

  def select_all(sql, *binds)
    ActiveRecord::Base.connection.select_all(ActiveRecord::Base.sanitize_sql_array([ sql, *binds ])).to_a
  end

  def load_sample_attributes(ids)
    return {} if ids.empty?

    sql = <<~SQL
      SELECT attr.sample_sample_id, field.name, attr.value
      FROM sal.sampleattribute attr
      JOIN sal.barcodefield field ON field.barcodefield_id = attr.barcodefield_barcodefield_id
      WHERE attr.sample_sample_id IN (?) AND attr.expired = 0 AND field.hidden = 0 AND field.barcodefield_id != 32
      ORDER BY field.name, attr.sampleattribute_id
    SQL
    select_all(sql, ids).group_by { |row| row["sample_sample_id"].to_i }
  end

  def load_thresholds(rows)
    job_ids = rows.map { |row| row["job_id"].to_i }.uniq
    @missing_threshold_job_count = if job_ids.empty?
      0
    else
      covered = select_all("SELECT job_id FROM public.result_search_imports WHERE job_id IN (?)", job_ids)
      (job_ids - covered.map { |row| row["job_id"].to_i }).size
    end
    sample_rows = if job_ids.empty?
      []
    else
      select_all(<<~SQL, job_ids, rows.map { |row| row["sample_id"].to_i }.uniq, customer.company_id, customer.company_id)
        SELECT DISTINCT rs."Job_id" AS job_id, rs.sample_id, tv.matrix_id, tv.testname_id,
          tv.min AS minimum, tv.max AS maximum, tv.warning, tv.top_unit_id, tv.bottom_unit_id,
          top_unit.textname AS top_units, bottom_unit.textname AS bottom_units,
          top_unit.base_unit_id AS top_unit_base, bottom_unit.base_unit_id AS bottom_unit_base,
          top_unit.multiplier AS top_unit_multiplier, bottom_unit.multiplier AS bottom_unit_multiplier,
          sets.name AS set_name, 'sample' AS source
        FROM sal_client.registered_samples rs
        JOIN public.result_search_imports covered ON covered.job_id = rs."Job_id"
        JOIN sal.contacts contact ON contact.contact_id = rs.contact_id
        JOIN sal.company_branches original ON original.branch_id = contact.com_branch_id
        JOIN sal.company_branches branch ON branch.branch_id = original.branch_view_id
        JOIN sal_client.trigger_sets sets ON sets.id = rs.trigger_set_id
        JOIN sal_client.trigger_values tv ON tv.trigger_set_id = sets.id AND tv.expired = 0
        LEFT JOIN sal.units top_unit ON top_unit.units_id = tv.top_unit_id
        LEFT JOIN sal.units bottom_unit ON bottom_unit.units_id = tv.bottom_unit_id
        WHERE rs."Job_id" IN (?) AND rs.sample_id IN (?) AND branch.cmpny_company_id = ?
          AND sets.company_id = ?
      SQL
    end
    selected_rows = if trigger_set_ids.empty?
      []
    else
      select_all(<<~SQL, trigger_set_ids.map(&:to_i), customer.company_id)
        SELECT tv.matrix_id, tv.testname_id, tv.min AS minimum, tv.max AS maximum, tv.warning,
          tv.top_unit_id, tv.bottom_unit_id, top_unit.textname AS top_units,
          bottom_unit.textname AS bottom_units, top_unit.base_unit_id AS top_unit_base,
          bottom_unit.base_unit_id AS bottom_unit_base, top_unit.multiplier AS top_unit_multiplier,
          bottom_unit.multiplier AS bottom_unit_multiplier, sets.name AS set_name, 'selected' AS source
        FROM sal_client.trigger_sets sets
        JOIN sal_client.trigger_values tv ON tv.trigger_set_id = sets.id AND tv.expired = 0
        LEFT JOIN sal.units top_unit ON top_unit.units_id = tv.top_unit_id
        LEFT JOIN sal.units bottom_unit ON bottom_unit.units_id = tv.bottom_unit_id
        WHERE sets.id IN (?) AND sets.company_id = ? AND sets.expired = 0 AND sets.trigger_set_type_id IS NULL
      SQL
    end
    ResultsTrendsThresholds.new(sample_rows, selected_rows)
  end
end
