require_relative "sal_source_copy"

class OnlineResultsImporter
  CHOSEN = 'SELECT rs.* FROM sal_client.registered_samples rs WHERE rs."Job_id" IN (%s)'.freeze
  SAMPLE_IDS = "SELECT sample_id FROM chosen WHERE sample_id IS NOT NULL".freeze
  RESULT_IDS = <<~SQL.squish.freeze
    SELECT r.test_result_id FROM sal.testresults r
    JOIN sal.tests_on_aliquot t ON t.test_on_sample_id = r.extractest_test_on_sample_id
    JOIN sal.aliquots a ON a.aliquiot_id = t.extract_aliquiot_id
    WHERE a.sample_sample_id IN (#{SAMPLE_IDS})
  SQL

  QUERIES = {
    "sal.companies" => <<~SQL.squish,
      SELECT company.* FROM sal.companies company WHERE company.company_id IN (
        SELECT branch.cmpny_company_id FROM sal.company_branches branch
        JOIN sal.company_branches original
          ON branch.branch_id = original.branch_id OR branch.branch_id = original.branch_view_id
        JOIN sal.contacts contact ON contact.com_branch_id = original.branch_id
        JOIN chosen ON chosen.contact_id = contact.contact_id
      )
    SQL
    "sal.company_branches" => <<~SQL.squish,
      SELECT branch.* FROM sal.company_branches branch WHERE EXISTS (
        SELECT 1 FROM sal.company_branches original
        JOIN sal.contacts contact ON contact.com_branch_id = original.branch_id
        JOIN chosen ON chosen.contact_id = contact.contact_id
        WHERE branch.branch_id = original.branch_id OR branch.branch_id = original.branch_view_id
      )
    SQL
    "sal.contacts" => "SELECT c.* FROM sal.contacts c WHERE c.contact_id IN (SELECT contact_id FROM chosen)",
    "sal.test_type" => nil,
    "sal.aliquots" => "SELECT a.* FROM sal.aliquots a WHERE a.sample_sample_id IN (#{SAMPLE_IDS})",
    "sal.tests_on_aliquot" => <<~SQL.squish,
      SELECT t.* FROM sal.tests_on_aliquot t
      WHERE t.extract_aliquiot_id IN (
        SELECT a.aliquiot_id FROM sal.aliquots a WHERE a.sample_sample_id IN (#{SAMPLE_IDS})
      )
    SQL
    "sal.testresults" => "SELECT r.* FROM sal.testresults r WHERE r.test_result_id IN (#{RESULT_IDS})",
    "sal.caveat" => <<~SQL.squish,
      SELECT caveat.* FROM sal.caveat caveat WHERE caveat.caveat_id IN (
        SELECT link.caveat_caveat_id FROM sal.caveattoresult link
        WHERE link.testresult_testresult_id IN (#{RESULT_IDS})
      )
    SQL
    "sal.caveattoresult" => <<~SQL.squish,
      SELECT link.* FROM sal.caveattoresult link WHERE link.testresult_testresult_id IN (#{RESULT_IDS})
    SQL
    "sal.report" => <<~SQL.squish,
      SELECT report.* FROM sal.report report WHERE report.jobissue_jobissue_id IN (
        SELECT issue.jobissue_id FROM sal.jobissue issue WHERE issue.job_job_id IN (SELECT "Job_id" FROM chosen)
      )
    SQL
    "sal_client.product_names" => "SELECT p.* FROM sal_client.product_names p WHERE p.id IN (SELECT product_name_id FROM chosen)",
    "sal_client.products" => "SELECT p.* FROM sal_client.products p WHERE p.id IN (SELECT product_id FROM chosen)",
    "sal_client.product_barcodefield_types" => <<~SQL.squish,
      SELECT typ.* FROM sal_client.product_barcodefield_types typ WHERE typ.id IN (
        SELECT field.product_barcodefield_type_id FROM sal_client.product_barcodefields field
        JOIN sal_client.registered_sample_attributes attr ON attr.product_barcodefield_id = field.id
        JOIN chosen ON chosen.id = attr.registered_sample_id
      )
    SQL
    "sal_client.product_barcodefields" => <<~SQL.squish,
      SELECT field.* FROM sal_client.product_barcodefields field WHERE field.id IN (
        SELECT attr.product_barcodefield_id FROM sal_client.registered_sample_attributes attr
        JOIN chosen ON chosen.id = attr.registered_sample_id
      )
    SQL
    "sal_client.attribute_options" => <<~SQL.squish,
      SELECT opt.* FROM sal_client.attribute_options opt WHERE opt.id IN (
        SELECT attr.attribute_option_id FROM sal_client.registered_sample_attributes attr
        JOIN chosen ON chosen.id = attr.registered_sample_id
        UNION
        SELECT field.default_attribute_option_id FROM sal_client.product_barcodefields field
        JOIN sal_client.registered_sample_attributes attr ON attr.product_barcodefield_id = field.id
        JOIN chosen ON chosen.id = attr.registered_sample_id
      )
    SQL
    "sal_client.test_schedules" => "SELECT s.* FROM sal_client.test_schedules s WHERE s.id IN (SELECT test_schedule_id FROM chosen)",
    "sal_client.trigger_sets" => "SELECT s.* FROM sal_client.trigger_sets s WHERE s.id IN (SELECT trigger_set_id FROM chosen)",
    "sal_client.trigger_values" => "SELECT v.* FROM sal_client.trigger_values v WHERE v.trigger_set_id IN (SELECT trigger_set_id FROM chosen)",
    "sal_client.registered_samples" => "SELECT chosen.* FROM chosen",
    "sal_client.registered_sample_attributes" => <<~SQL.squish,
      SELECT attr.* FROM sal_client.registered_sample_attributes attr WHERE attr.registered_sample_id IN (SELECT id FROM chosen)
    SQL
    "sal_client.registered_sample_tests" => <<~SQL.squish
      SELECT test.* FROM sal_client.registered_sample_tests test WHERE test.registered_sample_id IN (SELECT id FROM chosen)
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
    validate_jobs!(ids)
    @connection.transaction(requires_new: true) do
      @connection.execute("LOCK TABLE #{QUERIES.keys.join(', ')}, public.result_search_imports IN SHARE ROW EXCLUSIVE MODE")
      if append
        if @connection.select_value("SELECT EXISTS (SELECT 1 FROM public.result_search_imports WHERE job_id IN (#{ids.join(', ')}))")
          raise "Results data has already been imported for a selected job"
        end
      else
        (QUERIES.keys + [ "public.result_search_imports" ]).each do |table|
          raise "#{table} already contains data; refusing to replace it" if @connection.select_value("SELECT EXISTS (SELECT 1 FROM #{table})")
        end
      end
      counts = QUERIES.to_h { |table, query| [ table, import_table(table, query, ids, append: append) ] }
      @connection.execute(<<~SQL)
        INSERT INTO public.archive_customers (company_id, name)
        SELECT company_id, name FROM sal.companies
        ON CONFLICT (company_id) DO NOTHING
      SQL
      values = ids.map { |id| "(#{id}, CURRENT_TIMESTAMP)" }.join(", ")
      @connection.execute("INSERT INTO public.result_search_imports (job_id, extracted_at) VALUES #{values}")
      counts
    end
  ensure
    @oracle.rollback
  end

  private

  def validate_jobs!(ids)
    binds = ids.each_index.map { |index| ":id#{index}" }
    cursor = @oracle.parse("SELECT COUNT(*) FROM sal.jobs WHERE job_id IN (#{binds.join(', ')})")
    ids.each_with_index { |id, index| cursor.bind_param(binds[index], id) }
    cursor.exec
    raise "Not all selected jobs exist in Oracle" unless cursor.fetch.first.to_i == ids.length
    found = @connection.select_value("SELECT COUNT(*) FROM sal.jobs WHERE job_id IN (#{ids.join(', ')})").to_i
    raise "Not all selected jobs exist locally" unless found == ids.length
  ensure
    cursor&.close
  end

  def import_table(table, query, ids, append:)
    if query
      binds = ids.each_index.map { |index| ":id#{index}" }
      cursor = @oracle.parse("WITH chosen AS (#{format(CHOSEN, binds.join(', '))}) #{query}")
      ids.each_with_index { |id, index| cursor.bind_param(binds[index], id) }
    else
      cursor = @oracle.parse("SELECT * FROM #{table}")
    end
    cursor.exec
    if append
      SalSourceCopy.merge!(cursor, @connection, table, stage: "online_stage_#{table.tr('.', '_')}")
    else
      SalSourceCopy.copy!(cursor, @connection, table)
    end
  ensure
    cursor&.close
  end
end
