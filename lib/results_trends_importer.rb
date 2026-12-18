require_relative "sal_source_copy"

class ResultsTrendsImporter
  JOBS = "SELECT job_id FROM sal.jobs WHERE job_id IN (%s)".freeze
  SAMPLES = <<~SQL.squish.freeze
    SELECT si.sample_sample_id FROM sal.sample_issue si
    JOIN sal.jobissue ji ON ji.jobissue_id = si.jobissue_jobissue_id
    WHERE ji.job_job_id IN (SELECT job_id FROM chosen_jobs)
  SQL
  CONTACTS = <<~SQL.squish.freeze
    SELECT q.contact_view_id FROM sal.jobs j JOIN sal.quotes q ON q.quote_id = j.quote_quote_id
    WHERE j.job_id IN (SELECT job_id FROM chosen_jobs)
  SQL
  QUERIES = {
    "sal.companies" => [ "company_id", <<~SQL.squish ],
      SELECT c.* FROM sal.companies c WHERE c.company_id IN (
        SELECT b.cmpny_company_id FROM sal.company_branches b
        JOIN sal.company_branches original ON b.branch_id = original.branch_id OR b.branch_id = original.branch_view_id
        JOIN sal.contacts contact ON contact.com_branch_id = original.branch_id
        WHERE contact.contact_id IN (#{CONTACTS})
      )
    SQL
    "sal.company_branches" => [ "branch_id", <<~SQL.squish ],
      SELECT b.* FROM sal.company_branches b WHERE EXISTS (
        SELECT 1 FROM sal.company_branches original
        JOIN sal.contacts contact ON contact.com_branch_id = original.branch_id
        WHERE contact.contact_id IN (#{CONTACTS})
        AND (b.branch_id = original.branch_id OR b.branch_id = original.branch_view_id)
      )
    SQL
    "sal.contacts" => [ "contact_id", "SELECT c.* FROM sal.contacts c WHERE c.contact_id IN (#{CONTACTS})" ],
    "sal.tests_on_aliquot_state_names" => [ "name_id", "SELECT s.* FROM sal.tests_on_aliquot_state_names s" ],
    "sal.aliquots" => [ "aliquiot_id", "SELECT a.* FROM sal.aliquots a WHERE a.sample_sample_id IN (#{SAMPLES})" ],
    "sal.tests_on_aliquot" => [ "test_on_sample_id", <<~SQL.squish ],
      SELECT t.* FROM sal.tests_on_aliquot t WHERE t.extract_aliquiot_id IN (
        SELECT a.aliquiot_id FROM sal.aliquots a WHERE a.sample_sample_id IN (#{SAMPLES})
      )
    SQL
    "sal.testresults" => [ "test_result_id", <<~SQL.squish ]
      SELECT r.* FROM sal.testresults r WHERE r.extractest_test_on_sample_id IN (
        SELECT t.test_on_sample_id FROM sal.tests_on_aliquot t
        JOIN sal.aliquots a ON a.aliquiot_id = t.extract_aliquiot_id
        WHERE a.sample_sample_id IN (#{SAMPLES})
      )
    SQL
  }.freeze

  def initialize(oracle, connection)
    @oracle = oracle
    @connection = connection
  end

  def import!(job_ids, append: false)
    ids = job_ids.uniq
    raise ArgumentError, "Provide between 1 and 1000 positive job IDs" unless
      ids.length.between?(1, 1000) && ids.all? { |id| id.is_a?(Integer) && id.positive? }

    @oracle.exec("SET TRANSACTION READ ONLY")
    binds = ids.each_index.map { |index| ":id#{index}" }
    chosen = format(JOBS, binds.join(", "))
    cursor = @oracle.parse("SELECT COUNT(*) FROM sal.jobs WHERE job_id IN (#{binds.join(', ')})")
    ids.each_with_index { |id, index| cursor.bind_param(binds[index], id) }
    cursor.exec
    raise "Not all selected jobs exist in Oracle" unless cursor.fetch.first.to_i == ids.length
    cursor.close
    @connection.transaction(requires_new: true) do
      @connection.execute("LOCK TABLE #{QUERIES.keys.join(', ')}, public.results_trends_imports IN SHARE ROW EXCLUSIVE MODE")
      found = @connection.select_value("SELECT COUNT(*) FROM sal.jobs WHERE job_id IN (#{ids.join(', ')})").to_i
      raise "Not all selected jobs exist locally" unless found == ids.length
      imported_jobs = append ? "WHERE job_id IN (#{ids.join(', ')})" : ""
      if @connection.select_value("SELECT EXISTS (SELECT 1 FROM public.results_trends_imports #{imported_jobs})")
        raise "Trends data has already been imported"
      end

      counts = QUERIES.to_h do |table, (key, query)|
        cursor = @oracle.parse("WITH chosen_jobs AS (#{chosen}) #{query}")
        ids.each_with_index { |id, index| cursor.bind_param(binds[index], id) }
        cursor.exec
        raise "Unexpected primary key for #{table}" unless @connection.primary_key(table) == key
        count = SalSourceCopy.merge!(cursor, @connection, table, stage: "trend_stage_#{table.split('.').last}")
        [ table, count ]
      ensure
        cursor&.close
      end
      @connection.execute(<<~SQL)
        INSERT INTO public.archive_customers (company_id, name)
        SELECT company_id, name FROM sal.companies ON CONFLICT (company_id) DO NOTHING
      SQL
      values = ids.map { |id| "(#{id}, CURRENT_TIMESTAMP)" }.join(", ")
      @connection.execute("INSERT INTO public.results_trends_imports (job_id, extracted_at) VALUES #{values}")
      counts
    end
  ensure
    @oracle.rollback
  end
end
