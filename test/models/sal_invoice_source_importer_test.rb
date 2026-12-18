require "test_helper"
require_relative "../../lib/sal_invoice_source_importer"

class SalInvoiceSourceImporterTest < ActiveSupport::TestCase
  class Source
    TABLES = %w[INVOICE_TYPES CURRENCIES COMPANIES COMPANY_BRANCHES PEOPLE CONTACTS INVOICES INVOICE_ITEMS
                INVOICES_TO_JOBS INVOICE_DELIVERY].freeze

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
      table = TABLES.find { |name| sql.match?(/\ASELECT \w+\.\* FROM sal\.#{name}\b/i) }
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
    @connection.execute("INSERT INTO sal.jobs (job_id, quote_quote_id) VALUES (10, 1)")
    @connection.execute("INSERT INTO sal.jobissue (jobissue_id, com_branch_id, date_logged_in, logged_in_by, inspected_by, issue_number, number_of_samples_expected, report_due, job_job_id) VALUES (11, 2, '2024-01-01', 'Tester', 'Tester', 1, 1, '2024-01-05', 10)")
    @connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    @connection.execute("INSERT INTO sal.accreditation (accreditation_id, accreditation_name, expired, description, reportcode) VALUES (5, 'UKAS', 0, 'Accredited', 'U')")
    @connection.execute("INSERT INTO sal.techniques (techniqueid, technique_name, short_technique_name, expired, who_created, when_created) VALUES (6, 'Method', 'M', 0, 'Tester', '2024-01-01')")
    @connection.execute("INSERT INTO sal.testnames (testname_id, short_test_name, expired, full_test_name, phonetic_name, personnel, testname_date, preferred) VALUES (7, 'Lead', 0, 'Lead', 'Lead', 'Tester', '2024-01-01', 1)")
    @connection.execute("INSERT INTO sal.tests (test_id, expired, matrix_matrix_id, accredited_accreditation_id, technique_techniqueid, for_validation) VALUES (8, 0, 4, 5, 6, 0)")
    @connection.execute("INSERT INTO sal.tests_and_names (test_and_name_id, expired, test_test_id, testname_testname_id) VALUES (9, 0, 8, 7)")
  end

  def source_rows
    invoice = { "actioner" => "Tester", "when_invoiced" => Time.utc(2024, 1, 5),
                "invoiced_value" => BigDecimal("10.123"), "invoiced_premium" => 1, "jsn_state_id" => 1 }
    {
      "INVOICES" => [ invoice.merge("invoice_id" => 91, "invoice_invoice_id" => 90),
                      invoice.merge("invoice_id" => 90) ],
      "INVOICE_ITEMS" => [ { "invoice_item_id" => 100, "expired" => 1, "actioner" => "Tester",
                             "when_created" => Time.utc(2024, 1, 5), "invitem_count" => 2,
                             "value" => BigDecimal("2.345"), "testnname_test_and_name_id" => 9,
                             "invoice_invoice_id" => 91 } ],
      "INVOICES_TO_JOBS" => [ { "invoice_to_job_id" => 101, "expired" => 1, "actioner" => "Tester",
                                "whencreated" => Time.utc(2024, 1, 5), "invoice_invoice_id" => 91,
                                "jobissue_jobissue_id" => 11, "associated_invoice" => 90 } ]
    }
  end

  test "imports selected invoice and its ancestors including expired items and links" do
    source = Source.new(@connection, source_rows)
    counts = SalInvoiceSourceImporter.new(source, @connection).import!([ 91 ])
    assert_equal 2, counts.fetch("INVOICES")
    assert_equal "SET TRANSACTION READ ONLY", source.statements.first
    assert source.rolled_back
    assert_equal 90, @connection.select_value("SELECT invoice_invoice_id FROM sal.invoices WHERE invoice_id = 91")
    assert_equal BigDecimal("2.345"), @connection.select_value("SELECT value FROM sal.invoice_items WHERE invoice_item_id = 100")
    assert_equal 1, @connection.select_value("SELECT expired FROM sal.invoices_to_jobs WHERE invoice_to_job_id = 101")
  end

  test "rejects a missing selected invoice even when ancestry makes the total count match" do
    source = Source.new(@connection, source_rows)
    assert_raises(RuntimeError) { SalInvoiceSourceImporter.new(source, @connection).import!([ 91, 92 ]) }
    assert source.rolled_back
    assert_equal 0, @connection.select_value("SELECT COUNT(*) FROM sal.invoices")
  end

  test "rolls back copied invoices when a later table differs" do
    source = Source.new(@connection, source_rows)
    source.mismatched_table = "INVOICES_TO_JOBS"
    assert_raises(RuntimeError) { SalInvoiceSourceImporter.new(source, @connection).import!([ 91 ]) }
    assert source.rolled_back
    assert_equal 0, @connection.select_value("SELECT COUNT(*) FROM sal.invoices")
  end
end
