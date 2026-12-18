class OnlineResultsSearch
  include ActiveModel::Model
  include ActiveModel::Attributes

  PAGE_SIZE = 25
  RESULT_JOINS = <<~SQL.squish.freeze
    FROM sal.samples sample
    JOIN sal.sample_issue sample_issue ON sample_issue.sample_sample_id = sample.sample_id AND sample_issue.expired = 0
    JOIN sal.jobissue issue ON issue.jobissue_id = sample_issue.jobissue_jobissue_id
    JOIN sal.jobs current_job ON current_job.current_issue = issue.jobissue_id
    JOIN sal.aliquots aliquot ON aliquot.sample_sample_id = sample.sample_id
    JOIN sal.tests_on_aliquot toa ON toa.extract_aliquiot_id = aliquot.aliquiot_id AND toa.expired = 0
    JOIN sal.tests_and_names tan ON tan.test_and_name_id = toa.testnname_test_and_name_id
    JOIN sal.testnames testname ON testname.testname_id = tan.testname_testname_id
    JOIN sal.test_type test_type ON test_type.test_type_id = testname.test_type_test_type_id
      AND test_type.test_type_id IN (1, 2, 3, 4, 6, 7, 8, 9, 10)
    JOIN sal.tests test ON test.test_id = tan.test_test_id
    JOIN sal.techniques technique ON technique.techniqueid = test.technique_techniqueid
    JOIN sal.matrix matrix ON matrix.matrix_id = test.matrix_matrix_id
    JOIN sal.accreditation accreditation ON accreditation.accreditation_id = test.accredited_accreditation_id
    LEFT JOIN sal.testresults result ON result.extractest_test_on_sample_id = toa.test_on_sample_id
      AND result.state_of_result IN (0, 1, 2)
    LEFT JOIN sal_client.trigger_values trigger ON trigger.trigger_set_id = rs.trigger_set_id
      AND trigger.testname_id = testname.testname_id AND trigger.matrix_id = matrix.matrix_id AND trigger.expired = 0
    LEFT JOIN sal.testnames indicator ON indicator.testname_id = result.testname_testname_id
    LEFT JOIN sal.units top_unit ON top_unit.units_id = COALESCE(result.result_top_units, test.default_lod_units_top)
    LEFT JOIN sal.units bottom_unit ON bottom_unit.units_id = COALESCE(result.result_bottom_units, test.default_lod_units_bottom)
    LEFT JOIN sal.accreditation result_accreditation ON result_accreditation.accreditation_id = result.accreditation_id
  SQL
  EXCEEDED = <<~SQL.squish.freeze
    (result.result_value > trigger.max OR result.result_value < trigger.min
     OR (result.result_value IS NULL AND trigger.min > 0))
  SQL
  WARNING = <<~SQL.squish.freeze
    (trigger.warning IS NOT NULL AND result.result_value >= trigger.warning
     AND (trigger.max IS NULL OR result.result_value < trigger.max))
  SQL
  DATE_FIELDS = {
    "registered" => "rs.created_at",
    "tested" => "rs.date_of_test",
    "invoice" => "CASE WHEN receipt.date_received IS NULL OR rs.date_of_test IS NULL THEN NULL " \
      "ELSE GREATEST(receipt.date_received, rs.date_of_test) END"
  }.freeze

  attribute :branch, :string
  attribute :date_type, :string, default: "registered"
  attribute :from_date, :string
  attribute :to_date, :string
  attribute :job_number, :string
  attribute :test_name, :string
  attribute :product_name, :string
  attribute :testing_template, :string
  attribute :result_type, :string, default: "all"
  attribute :retest_id, :string
  attribute :page, :string, default: "1"
  attr_accessor :attribute_filters
  attr_reader :customer, :records, :more, :results, :sample_attributes, :caveats, :report_counts, :registration_tests

  validates :date_type, inclusion: { in: DATE_FIELDS.keys }
  validates :result_type, inclusion: { in: %w[all exceeded warnings] }
  validates :page, format: { with: /\A[1-9][0-9]{0,8}\z/ }
  validates :branch, :job_number, :retest_id, format: { with: /\A[1-9][0-9]{0,37}\z/ }, allow_blank: true
  validates :test_name, :product_name, :testing_template, length: { maximum: 240 }
  validate :validate_dates_and_attributes

  def initialize(customer, attributes = {})
    @customer = customer
    @attribute_filters = {}
    super(attributes)
  end

  def branch_options
    base_scope.reselect("DISTINCT branch.branch_view_id AS id, branch.name AS name")
      .where.not("branch.branch_view_id" => nil).order("branch.name", "branch.branch_view_id").map do |record|
        [ record.read_attribute("name"), record.read_attribute("id") ]
      end
  end

  def attribute_options
    sql = <<~SQL
      SELECT DISTINCT field.barcodefield_id AS id, field.name
      FROM sal_client.registered_samples rs
      JOIN sal.contacts contact ON contact.contact_id = rs.contact_id
      JOIN sal.company_branches original ON original.branch_id = contact.com_branch_id
      JOIN sal.company_branches branch ON branch.branch_id = original.branch_view_id
      JOIN sal_client.registered_sample_attributes attr ON attr.registered_sample_id = rs.id
      JOIN sal_client.product_barcodefields product_field ON product_field.id = attr.product_barcodefield_id
      JOIN sal.barcodefield field ON field.barcodefield_id = product_field.barcode_field_id
      WHERE branch.cmpny_company_id = ? AND branch.expired IN (0, 1) AND rs.expired_at IS NULL
      ORDER BY field.name, field.barcodefield_id
    SQL
    select_all(sql, customer.company_id)
  end

  def search
    return false unless valid?

    scope = filtered_scope
    rows = scope.order("rs.created_at DESC NULLS LAST, rs.id DESC")
      .limit(PAGE_SIZE + 1).offset((page.to_i - 1) * PAGE_SIZE).to_a
    @more = rows.length > PAGE_SIZE
    @records = rows.first(PAGE_SIZE)
    load_page_data
    true
  end

  def visible_results(sample)
    results.fetch(sample.id, []).select do |result|
      result.matches_limit_filter?(result_type) &&
        (test_name.blank? || [ result[:full_test_name], result[:short_test_name] ].compact.any? {
          |name| name.downcase.include?(test_name.downcase)
        })
    end
  end

  def test_counts(sample)
    unless sample.receipt_id
      return [ 0, registration_tests.fetch(sample.id, 0) ]
    end

    rows = results.fetch(sample.id, []).uniq { |result| [ result[:sample_issue_id], result[:toa_id], result[:test_result_id] ] }
    [ rows.count { |result| result[:test_result_id] }, rows.size ]
  end

  def review_status(sample)
    rows = results.fetch(sample.id, []).reject { |result| [ 8, 9 ].include?(result[:test_type_id].to_i) }
      .uniq { |result| [ result[:sample_issue_id], result[:toa_id], result[:test_result_id] ] }
    return "Preliminary" if rows.empty?
    return "Unavailable (testing date missing)" unless sample.date_of_test
    return "Unavailable (before 23 Jun 2014)" if sample.date_of_test.to_date < Date.new(2014, 6, 23)

    rows.all? { |result| result[:state_of_result] == 2 } ? "Reviewed" : "Preliminary"
  end

  private

  def validate_dates_and_attributes
    if from_date.present? || to_date.present?
      begin
        @from = Date.iso8601(from_date.to_s)
        @to = Date.iso8601(to_date.to_s)
        errors.add(:to_date, "must not precede the start date") if @to < @from
      rescue Date::Error
        errors.add(:base, "Enter both dates in YYYY-MM-DD format")
      end
    end
    unless attribute_filters.is_a?(Hash) && attribute_filters.all? { |key, value|
      key.to_s.match?(/\A[1-9][0-9]{0,37}\z/) && value.is_a?(String) && value.length <= 240
    }
      errors.add(:base, "Invalid sample attribute filters")
    end
  end

  def base_scope
    SalClient::RegisteredSample.from("sal_client.registered_samples rs")
      .joins("JOIN sal.contacts contact ON contact.contact_id = rs.contact_id")
      .joins("JOIN sal.company_branches original ON original.branch_id = contact.com_branch_id")
      .joins("JOIN sal.company_branches branch ON branch.branch_id = original.branch_view_id")
      .joins("LEFT JOIN sal.receipts receipt ON receipt.recieve_id = rs.receipt_id")
      .joins("LEFT JOIN sal_client.product_names product_name ON product_name.id = rs.product_name_id")
      .joins("LEFT JOIN sal_client.products product ON product.id = rs.product_id")
      .joins("LEFT JOIN sal_client.test_schedules schedule ON schedule.id = rs.test_schedule_id")
      .joins('LEFT JOIN sal.jobs job ON job.job_id = rs."Job_id"')
      .joins("LEFT JOIN sal.jobissue current_issue ON current_issue.jobissue_id = job.current_issue")
      .joins("LEFT JOIN public.job_snapshots snapshot ON snapshot.id = current_issue.jobissue_id")
      .where("branch.cmpny_company_id = ? AND branch.expired IN (0, 1) AND rs.expired_at IS NULL", customer.company_id)
      .select("rs.*, branch.name AS archive_branch_name, branch.branch_view_id AS archive_branch_id, " \
              "receipt.date_received AS archive_received, product_name.name AS archive_product_name, " \
              "product.name AS archive_template_name, schedule.name AS archive_schedule_name, " \
              "current_issue.report_due AS archive_report_due, snapshot.id AS archive_job_snapshot_id")
  end

  def filtered_scope
    scope = base_scope
    scope = scope.where("branch.branch_view_id = ?", branch.to_i) if branch.present?
    scope = scope.where("rs.retest_id = ?", retest_id.to_i) if retest_id.present?
    if job_number.present?
      scope = scope.where('rs."Job_id" = ?', job_number.to_i)
    elsif @from && @to
      scope = scope.where("#{DATE_FIELDS.fetch(date_type)} >= ? AND #{DATE_FIELDS.fetch(date_type)} < ?",
                          @from, @to + 1.day)
      scope = scope.where('rs."Job_id" IS NOT NULL') if date_type == "invoice"
    end
    product_name.to_s.split.each { |word| scope = scope.where("product_name.name ILIKE ?", pattern(word)) }
    scope = scope.where("product.name ILIKE ?", pattern(testing_template)) if testing_template.present?
    attribute_filters.each do |id, value|
      next if value.blank?

      scope = scope.where(<<~SQL.squish, id.to_i, pattern(value), pattern(value))
        EXISTS (
          SELECT 1 FROM sal_client.registered_sample_attributes attr
          JOIN sal_client.product_barcodefields field ON field.id = attr.product_barcodefield_id
          LEFT JOIN sal_client.attribute_options option ON option.id = attr.attribute_option_id
          WHERE attr.registered_sample_id = rs.id AND field.barcode_field_id = ?
            AND (attr.value ILIKE ? OR option.name ILIKE ?)
        )
      SQL
    end
    if test_name.present? || result_type != "all"
      clauses = [ "sample.sample_id = rs.sample_id", "sample.expired = 0" ]
      binds = []
      if test_name.present?
        clauses << "(testname.full_test_name ILIKE ? OR testname.short_test_name ILIKE ?)"
        binds.concat([ pattern(test_name), pattern(test_name) ])
      end
      clauses << (result_type == "exceeded" ? EXCEEDED : "(#{EXCEEDED} OR #{WARNING})") unless result_type == "all"
      scope = scope.where("EXISTS (SELECT 1 #{RESULT_JOINS} WHERE #{clauses.join(' AND ')})", *binds)
    end
    scope
  end

  def pattern(value)
    "%#{ActiveRecord::Base.sanitize_sql_like(value.to_s)}%"
  end

  def select_all(sql, *binds)
    ActiveRecord::Base.connection.select_all(ActiveRecord::Base.sanitize_sql_array([ sql, *binds ])).to_a
  end

  def load_page_data
    @results = {}
    @sample_attributes = {}
    @caveats = {}
    @report_counts = {}
    @registration_tests = {}
    ids = records.map(&:id)
    return if ids.empty?

    result_sql = <<~SQL
      SELECT rs.id AS registered_id, sample_issue.sample_issue_id AS sample_issue_id,
             toa.test_on_sample_id AS toa_id, test_type.test_type_id AS test_type_id,
             testname.full_test_name, testname.short_test_name, technique.prefix, technique.postfix,
             technique.short_technique_name, matrix.matrix_name, accreditation.accreditation_name,
             result_accreditation.accreditation_name AS result_accreditation_name,
             test.significant_figures, test.maximum_decimal_places, test.lod_is_changeable, test.default_lod,
             tan.limit_of_reporting, result.test_result_id, result.result_value, result.state_of_result,
             result.not_detected, result.no_result_obtained, result.reported_lod,
             result.date_of_test AS result_date, result.analyst, result.uncertainty,
             indicator.short_test_name AS indicator_name, top_unit.name AS top_unit, bottom_unit.name AS bottom_unit,
             trigger.min AS minimum, trigger.max AS maximum, trigger.warning, issue.date_logged_in
      FROM sal_client.registered_samples rs
      #{RESULT_JOINS.sub(/\AFROM sal\.samples sample/, 'JOIN sal.samples sample ON sample.sample_id = rs.sample_id')}
      WHERE rs.id IN (?) AND sample.expired = 0
      ORDER BY rs.id, testname.full_test_name, toa.test_on_sample_id, result.test_result_id, trigger.id
    SQL
    select_all(result_sql, ids).each do |row|
      (@results[row["registered_id"].to_i] ||= []) << OnlineResult.new(row)
    end
    load_attributes(ids)
    load_caveats(ids)
    load_counts(ids)
  end

  def load_attributes(ids)
    sql = <<~SQL
      SELECT attr.registered_sample_id, field.name, attr.value, option.name AS option_name,
             product_field.product_barcodefield_type_id
      FROM sal_client.registered_sample_attributes attr
      JOIN sal_client.product_barcodefields product_field ON product_field.id = attr.product_barcodefield_id
      JOIN sal.barcodefield field ON field.barcodefield_id = product_field.barcode_field_id
      LEFT JOIN sal_client.attribute_options option ON option.id = attr.attribute_option_id
      WHERE attr.registered_sample_id IN (?)
      ORDER BY field.name, attr.id
    SQL
    select_all(sql, ids).each { |row| (@sample_attributes[row["registered_sample_id"].to_i] ||= []) << row }
  end

  def load_caveats(ids)
    sql = <<~SQL
      SELECT rs.id AS registered_id, caveat.description, testname.full_test_name, toa.expired AS test_expired
      FROM sal_client.registered_samples rs
      JOIN sal.aliquots aliquot ON aliquot.sample_sample_id = rs.sample_id
      JOIN sal.tests_on_aliquot toa ON toa.extract_aliquiot_id = aliquot.aliquiot_id
      JOIN sal.tests_and_names tan ON tan.test_and_name_id = toa.testnname_test_and_name_id
      JOIN sal.testnames testname ON testname.testname_id = tan.testname_testname_id
      JOIN sal.testresults result ON result.extractest_test_on_sample_id = toa.test_on_sample_id
        AND result.state_of_result IN (0, 1, 2)
      JOIN sal.caveattoresult link ON link.testresult_testresult_id = result.test_result_id AND link.expired = 0
      JOIN sal.caveat caveat ON caveat.caveat_id = link.caveat_caveat_id
      WHERE rs.id IN (?)
      ORDER BY rs.id, link.caveattoresult_id
    SQL
    select_all(sql, ids).each { |row| (@caveats[row["registered_id"].to_i] ||= []) << row }
  end

  def load_counts(ids)
    sql = <<~SQL
      SELECT rs.id AS registered_id, COUNT(report.report_id) AS count
      FROM sal_client.registered_samples rs
      JOIN sal.jobs job ON job.job_id = rs."Job_id"
      JOIN sal.report report ON report.jobissue_jobissue_id = job.current_issue AND report.jsn_state_id IN (14, 26)
      WHERE rs.id IN (?) GROUP BY rs.id
    SQL
    select_all(sql, ids).each { |row| @report_counts[row["registered_id"].to_i] = row["count"] }
    sql = <<~SQL
      SELECT registered_sample_id, COUNT(*) AS count FROM sal_client.registered_sample_tests
      WHERE registered_sample_id IN (?) AND expired = 0 GROUP BY registered_sample_id
    SQL
    select_all(sql, ids).each { |row| @registration_tests[row["registered_sample_id"].to_i] = row["count"] }
  end
end
