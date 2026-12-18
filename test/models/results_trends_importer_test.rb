require "test_helper"
require_relative "../../lib/results_trends_importer"

class ResultsTrendsImporterTest < ActiveSupport::TestCase
  class Source
    attr_reader :statements, :rolled_back

    class Cursor
      def initialize(columns, rows)
        @columns = columns.map(&:upcase)
        @rows = rows
      end

      def bind_param(*) = nil
      def exec; end
      def close; end
      def get_col_names = @columns
      def fetch = @rows.shift
    end

    def initialize(connection)
      @connection = connection
      @statements = []
    end

    def exec(statement) = @statements << statement
    def rollback = @rolled_back = true

    def parse(sql)
      @statements << sql
      return Cursor.new([], [ [ 1 ] ]) if sql.start_with?("SELECT COUNT(*) FROM sal.jobs")

      table = ResultsTrendsImporter::QUERIES.find { |_name, (_key, query)| sql.end_with?(query) }&.first
      raise "Unexpected SQL" unless table

      columns = @connection.columns(table).map(&:name)
      data = case table
      when "sal.companies"
        { "company_id" => 3, "name" => "Company", "expired" => 0, "createdby" => "Tester",
          "dont_email_invoices" => 0, "credit_review_date" => Time.utc(2024), "credit_check_status_id" => 1 }
      when "sal.tests_on_aliquot_state_names"
        { "name_id" => 1, "name" => "Source state" }
      end
      Cursor.new(columns, data ? [ columns.map { |column| data[column] } ] : [])
    end
  end

  setup do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (1, '2024-01-01', 2, 3)")
    connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (10, 1)")
    @source = Source.new(connection)
  end

  test "imports source dependencies and records coverage in a read-only Oracle transaction" do
    connection = ActiveRecord::Base.connection
    counts = ResultsTrendsImporter.new(@source, connection).import!([ 10 ])
    assert_equal 1, counts.fetch("sal.tests_on_aliquot_state_names")
    assert_equal "Source state", connection.select_value("SELECT name FROM sal.tests_on_aliquot_state_names WHERE name_id = 1")
    assert_equal 1, connection.select_value("SELECT COUNT(*) FROM public.results_trends_imports WHERE job_id = 10")
    assert_equal "SET TRANSACTION READ ONLY", @source.statements.first
    assert @source.rolled_back
  end

  test "conflicting earlier source data aborts without overwriting or recording coverage" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.tests_on_aliquot_state_names (name_id, name) VALUES (1, 'Existing state')")
    assert_raises(RuntimeError) { ResultsTrendsImporter.new(@source, connection).import!([ 10 ]) }
    assert_equal "Existing state", connection.select_value("SELECT name FROM sal.tests_on_aliquot_state_names WHERE name_id = 1")
    assert_equal 0, connection.select_value("SELECT COUNT(*) FROM sal.companies WHERE company_id = 3")
    assert_equal 0, connection.select_value("SELECT COUNT(*) FROM public.results_trends_imports")
    assert @source.rolled_back
  end

  test "append imports another job but refuses to refresh an imported job" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (11, 1)")
    ResultsTrendsImporter.new(@source, connection).import!([ 10 ])
    ResultsTrendsImporter.new(Source.new(connection), connection).import!([ 11 ], append: true)
    assert_equal 2, connection.select_value("SELECT COUNT(*) FROM public.results_trends_imports")
    assert_raises(RuntimeError) { ResultsTrendsImporter.new(Source.new(connection), connection).import!([ 10 ], append: true) }
    assert_equal 2, connection.select_value("SELECT COUNT(*) FROM public.results_trends_imports")
  end
end
