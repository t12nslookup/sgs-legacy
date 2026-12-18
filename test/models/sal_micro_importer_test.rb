require "test_helper"
require_relative "../../lib/sal_micro_reference_importer"
require_relative "../../lib/sal_micro_review_importer"

class SalMicroImporterTest < ActiveSupport::TestCase
  class Source
    attr_reader :statements, :rolled_back
    attr_accessor :mismatched_table, :job_count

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

    def initialize(connection, rows = {})
      @connection = connection
      @rows = rows
      @statements = []
      @job_count = 1
    end

    def exec(sql) = @statements << sql

    def parse(sql)
      @statements << sql
      return Cursor.new([], [ [ job_count ] ]) if sql.start_with?("SELECT COUNT(*) FROM sal.jobs")

      tables = SalMicroReferenceImporter::TABLES + SalMicroReviewImporter::QUERIES.keys
      table = tables.find { |name| sql.match?(/\ASELECT (?:\*|\w+\.\*) FROM sal\.#{name}\b/i) }
      raise "Unexpected SQL" unless table

      columns = @connection.columns("sal.#{table.downcase}").map(&:name)
      columns << "unexpected" if table == mismatched_table
      rows = @rows.fetch(table, []).map { |values| columns.map { |column| values[column] } }
      Cursor.new(columns, rows)
    end

    def rollback = @rolled_back = true
  end

  test "imports reference definitions and validates dependent source constraints" do
    connection = ActiveRecord::Base.connection
    source = Source.new(connection, "TEST_ON_SAMPLE_TYPE" => [ { "type_id" => 1, "type_name" => "Manual" } ])
    counts = SalMicroReferenceImporter.new(source, connection).import!
    assert_equal 1, counts.fetch("TEST_ON_SAMPLE_TYPE")
    assert source.rolled_back
    assert_equal "SET TRANSACTION READ ONLY", source.statements.first
    assert_equal true, connection.select_value("SELECT convalidated FROM pg_constraint WHERE conname = 'sys_c0078621' AND conrelid = 'sal.tests_on_samples'::regclass")
  end

  test "imports receipts and expired sample attributes for selected jobs" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (1, '2024-01-01', 2, 3)")
    connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (10, 1)")
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    connection.execute("INSERT INTO sal.trivial_matrix (trivial_id, trivial_name, creator, when_created, expired, matrix_matrix_id, regulatory_trivial) VALUES (5, 'Water', 'Tester', '2024-01-01', 0, 4, 0)")
    connection.execute("INSERT INTO sal.samples (sample_id, storage, on_hold, expired, sample_number, trivialmat_trivial_id) VALUES (20, 1, 0, 0, 1, 5)")
    connection.execute("INSERT INTO sal.barcodefield (barcodefield_id, name, barcode, expired, editable) VALUES (7, 'Batch', 'B', 0, 1)")
    source = Source.new(connection, {
      "RECEIPTS" => [ { "recieve_id" => 40, "received_by" => "Tester", "date_received" => Time.utc(2024, 1, 1),
                         "number_of_items" => 2, "description_of_items" => "Samples", "class_of_item" => 1, "need_quote" => 0 } ],
      "RECEIPTS_TO_JOBS" => [ { "receipt_to_job_id" => 41, "expired" => 1, "whoattached" => "Tester",
                                "whenattached" => Time.utc(2024, 1, 1), "job_job_id" => 10, "receive_recieve_id" => 40 } ],
      "SAMPLEATTRIBUTE" => [ { "sampleattribute_id" => 42, "barcodefield_barcodefield_id" => 7, "value" => "Lot 1",
                              "expired" => 1, "sample_sample_id" => 20, "locked" => 0 } ]
    })
    counts = SalMicroReviewImporter.new(source, connection).import!([ 10 ])
    assert_equal 1, counts.fetch("SAMPLEATTRIBUTE")
    assert source.rolled_back
    assert_equal "Lot 1", connection.select_value("SELECT value FROM sal.sampleattribute WHERE sampleattribute_id = 42")
    assert_equal 1, connection.select_value("SELECT expired FROM sal.receipts_to_jobs WHERE receipt_to_job_id = 41")
    assert_equal 1, connection.select_value("SELECT COUNT(*) FROM public.micro_review_imports WHERE job_id = 10")
    assert(source.statements.any? { |sql| sql.include?("CONNECT BY NOCYCLE") })
  end

  test "refuses missing source jobs before importing details" do
    source = Source.new(ActiveRecord::Base.connection)
    source.job_count = 0
    assert_raises(RuntimeError) { SalMicroReviewImporter.new(source, ActiveRecord::Base.connection).import!([ 10 ]) }
    assert source.rolled_back
    assert_equal 0, ActiveRecord::Base.connection.select_value("SELECT COUNT(*) FROM sal.receipts")
  end
end
