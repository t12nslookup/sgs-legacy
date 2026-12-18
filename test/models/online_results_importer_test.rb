require "test_helper"
require_relative "../../lib/online_results_importer"

class OnlineResultsImporterTest < ActiveSupport::TestCase
  class Source
    attr_reader :statements, :rolled_back
    attr_accessor :mismatch

    class Cursor
      def initialize(columns, rows)
        @columns = columns.map { |name| name == "Job_id" ? name : name.upcase }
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

    def exec(sql) = @statements << sql
    def rollback = @rolled_back = true

    def parse(sql)
      @statements << sql
      return Cursor.new([], [ [ 1 ] ]) if sql.start_with?("SELECT COUNT(*) FROM sal.jobs")

      table = OnlineResultsImporter::QUERIES.find do |name, query|
        query ? sql.end_with?(query) : sql == "SELECT * FROM #{name}"
      end&.first
      raise "Unexpected SQL: #{sql}" unless table

      columns = @connection.columns(table).map(&:name)
      columns << "unexpected" if table == mismatch
      values = table == "sal_client.registered_samples" ? { "id" => 22, "Job_id" => 10 } : nil
      Cursor.new(columns, values ? [ columns.map { |column| values[column] } ] : [])
    end
  end

  setup do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (1, '2024-01-01', 2, 3)")
    connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (10, 1)")
    @source = Source.new(connection)
  end

  test "imports original mixed-case job IDs and records coverage atomically" do
    connection = ActiveRecord::Base.connection
    counts = OnlineResultsImporter.new(@source, connection).import!([ 10 ])
    assert_equal 1, counts.fetch("sal_client.registered_samples")
    assert_equal 10, connection.select_value('SELECT "Job_id" FROM sal_client.registered_samples WHERE id = 22')
    assert_equal 1, connection.select_value("SELECT COUNT(*) FROM public.result_search_imports WHERE job_id = 10")
    assert_equal "SET TRANSACTION READ ONLY", @source.statements.first
    assert @source.rolled_back
  end

  test "rolls back copied data and coverage when source columns differ" do
    connection = ActiveRecord::Base.connection
    @source.mismatch = "sal_client.registered_sample_tests"
    assert_raises(RuntimeError) { OnlineResultsImporter.new(@source, connection).import!([ 10 ]) }
    assert_equal 0, connection.select_value("SELECT COUNT(*) FROM sal_client.registered_samples")
    assert_equal 0, connection.select_value("SELECT COUNT(*) FROM public.result_search_imports")
    assert @source.rolled_back
  end

  test "append preserves existing rows and refuses to refresh covered jobs" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (11, 1)")
    OnlineResultsImporter.new(@source, connection).import!([ 10 ])
    OnlineResultsImporter.new(Source.new(connection), connection).import!([ 11 ], append: true)
    assert_equal 2, connection.select_value("SELECT COUNT(*) FROM public.result_search_imports")
    assert_equal 1, connection.select_value("SELECT COUNT(*) FROM sal_client.registered_samples")
    assert_raises(RuntimeError) { OnlineResultsImporter.new(Source.new(connection), connection).import!([ 10 ], append: true) }
  end
end
