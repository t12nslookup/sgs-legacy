require "test_helper"
require_relative "../../lib/sal_job_source_importer"

class SalJobSourceImporterTest < ActiveSupport::TestCase
  class Source
    attr_reader :statements, :rolled_back
    attr_accessor :mismatched_table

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

    def initialize(connection, rows)
      @connection = connection
      @rows = rows
      @statements = []
    end

    def exec(sql) = @statements << sql

    def parse(sql)
      @statements << sql
      table = SalJobSourceImporter::QUERIES.keys.find { |name| sql.match?(/\ASELECT \w+\.\* FROM sal\.#{name}\b/i) }
      raise "Unexpected SQL" unless table

      columns = @connection.columns("sal.#{table.downcase}").map(&:name)
      columns << "unexpected" if table == mismatched_table
      rows = @rows.fetch(table, []).map { |values| columns.map { |column| values[column] } }
      Cursor.new(columns, rows)
    end

    def rollback = @rolled_back = true
  end

  setup do
    @connection = ActiveRecord::Base.connection
    @connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (1, '2024-01-01', 2, 3)")
    @connection.execute("INSERT INTO sal.attempts (attempt_id, quoter, accessed_time, current_state, quote_quote_id, incremental_quote) VALUES (2, 'Tester', '2024-01-01', 1, 1, 0)")
    @connection.execute("INSERT INTO sal.quote_items (item_id, quote_price, expired, attempt_attempt_id, hidden) VALUES (3, 10, 0, 2, 0)")
    @connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    @connection.execute("INSERT INTO sal.trivial_matrix (trivial_id, trivial_name, creator, when_created, expired, matrix_matrix_id, regulatory_trivial) VALUES (5, 'Water', 'Tester', '2024-01-01', 0, 4, 0)")
  end

  def source_rows
    {
      "JOBS" => [ { "job_id" => 10, "quote_quote_id" => 1, "current_issue" => 11 } ],
      "JOBISSUE" => [ { "jobissue_id" => 11, "com_branch_id" => 2, "date_logged_in" => Time.utc(2024, 1, 1),
                        "logged_in_by" => "Tester", "inspected_by" => "Tester", "issue_number" => 1,
                        "number_of_samples_expected" => 1, "report_due" => Time.utc(2024, 1, 5), "job_job_id" => 10 } ],
      "SAMPLES" => [
        { "sample_id" => 20, "storage" => 1, "on_hold" => 0, "expired" => 0, "sample_number" => 1,
          "trivialmat_trivial_id" => 5, "sample_sample_id" => 21, "customer_depth" => "1.25 - 2m" },
        { "sample_id" => 21, "storage" => 1, "on_hold" => 0, "expired" => 1, "sample_number" => 2,
          "trivialmat_trivial_id" => 5 }
      ],
      "SAMPLE_ISSUE" => [ { "sample_issue_id" => 30, "sample_sample_id" => 20,
                            "jobissue_jobissue_id" => 11, "expired" => 1 } ],
      "TESTS_ON_SAMPLES" => [ { "test_on_sample_id" => 40, "sample_sample_id" => 20,
                                "quoteitem_item_id" => 3, "expired" => 1 } ]
    }
  end

  test "retains job issue, sample ancestry, expired links and textual depths" do
    source = Source.new(@connection, source_rows)
    counts = SalJobSourceImporter.new(source, @connection).import!([ 10 ])
    @connection.execute("SET CONSTRAINTS sys_c0027535 IMMEDIATE")
    assert_equal 2, counts.fetch("SAMPLES")
    assert_equal "SET TRANSACTION READ ONLY", source.statements.first
    assert source.rolled_back
    assert(source.statements.any? { |sql| sql.include?("CONNECT BY NOCYCLE") })
    assert_equal "1.25 - 2m", @connection.select_value("SELECT customer_depth FROM sal.samples WHERE sample_id = 20")
    assert_equal 21, @connection.select_value("SELECT sample_sample_id FROM sal.samples WHERE sample_id = 20")
    assert_equal 1, @connection.select_value("SELECT expired FROM sal.tests_on_samples WHERE test_on_sample_id = 40")
  end

  test "rolls back earlier job rows on a later source mismatch" do
    source = Source.new(@connection, source_rows)
    source.mismatched_table = "TESTS_ON_SAMPLES"
    assert_raises(RuntimeError) { SalJobSourceImporter.new(source, @connection).import!([ 10 ]) }
    assert source.rolled_back
    assert_equal 0, @connection.select_value("SELECT COUNT(*) FROM sal.jobs")
    assert_equal 0, @connection.select_value("SELECT COUNT(*) FROM sal.samples")
  end
end
