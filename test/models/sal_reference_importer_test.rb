require "test_helper"
require_relative "../../lib/sal_reference_importer"

class SalReferenceImporterTest < ActiveSupport::TestCase
  class Source
    attr_reader :statements, :rolled_back
    attr_accessor :mismatched_table

    class Cursor
      def initialize(columns, rows)
        @columns = columns.map(&:upcase)
        @rows = rows
      end

      def exec; end
      def close; end
      def get_col_names = @columns
      def fetch = @rows.shift
    end

    def initialize(connection, rows = {})
      @connection = connection
      @rows = rows
      @statements = []
    end

    def exec(sql)
      @statements << sql
    end

    def parse(sql)
      @statements << sql
      table = sql.delete_prefix("SELECT * FROM SAL.")
      columns = @connection.columns("sal.#{table.downcase}").map(&:name)
      columns << "unexpected" if table == mismatched_table
      rows = @rows.fetch(table, []).map { |values| columns.map { |column| values[column] } }
      Cursor.new(columns, rows)
    end

    def rollback
      @rolled_back = true
    end
  end

  test "imports source names, expired definitions and relational joins without losing values" do
    connection = ActiveRecord::Base.connection
    now = Time.utc(2024, 1, 2, 15, 16, 17)
    source = Source.new(connection, {
      "UNITS" => [ { "units_id" => 1, "name" => "mg", "multiplier" => BigDecimal("0.001"),
                     "textname" => "mg\tper\nunit" } ],
      "ACCREDITATION" => [ { "accreditation_id" => 3, "accreditation_name" => "UKAS", "expired" => 0,
                             "description" => "Accredited", "reportcode" => "U" } ],
      "MATRIX" => [ { "matrix_id" => 2, "matrix_name" => "Water", "expired" => 0,
                      "actioner" => "Tester", "when_created" => now } ],
      "TECHNIQUES" => [ { "techniqueid" => 4, "technique_name" => "Method", "short_technique_name" => "M",
                          "expired" => 0, "who_created" => "Tester", "when_created" => now } ],
      "TESTNAMES" => [ { "testname_id" => 5, "short_test_name" => "Lead", "expired" => 0,
                         "full_test_name" => "Lead", "phonetic_name" => "Lead", "personnel" => "Tester",
                         "testname_date" => now, "preferred" => 1 } ],
      "TESTS" => [ { "test_id" => 6, "expired" => 0, "matrix_matrix_id" => 2,
                     "accredited_accreditation_id" => 3, "technique_techniqueid" => 4, "for_validation" => 0 } ],
      "TESTS_AND_NAMES" => [ { "test_and_name_id" => 7, "expired" => 1, "test_test_id" => 6,
                               "testname_testname_id" => 5, "limit_of_reporting" => BigDecimal("0.025"),
                               "reporting_units_top" => 1 } ]
    })

    counts = SalReferenceImporter.new(source, connection).import!
    assert_equal 1, counts.fetch("TESTS_AND_NAMES")
    assert_equal "SET TRANSACTION READ ONLY", source.statements.first
    assert source.rolled_back
    row = connection.select_one(<<~SQL)
      SELECT n.expired, n.limit_of_reporting, u.textname, t.matrix_matrix_id
        FROM sal.tests_and_names n
        JOIN sal.tests t ON t.test_id = n.test_test_id
        JOIN sal.units u ON u.units_id = n.reporting_units_top
       WHERE n.test_and_name_id = 7
    SQL
    assert_equal 1, row["expired"].to_i
    assert_equal BigDecimal("0.025"), row["limit_of_reporting"]
    assert_equal "mg\tper\nunit", row["textname"]
    assert_equal 2, row["matrix_matrix_id"].to_i
    assert_equal now, connection.select_value("SELECT when_created FROM sal.matrix WHERE matrix_id = 2")
  end

  test "rolls back all copied tables on source schema mismatch" do
    connection = ActiveRecord::Base.connection
    source = Source.new(connection, "UNITS" => [ { "units_id" => 1, "name" => "mg", "multiplier" => 1 } ])
    source.mismatched_table = "TESTNAMES"
    assert_raises(RuntimeError) { SalReferenceImporter.new(source, connection).import! }
    assert source.rolled_back
    assert_equal 0, connection.select_value("SELECT COUNT(*) FROM sal.units")
  end

  test "refuses to overwrite existing reference data" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.units (units_id, name, multiplier) VALUES (9, 'existing', 1)")
    source = Source.new(connection)
    assert_raises(RuntimeError) { SalReferenceImporter.new(source, connection).import! }
    assert source.rolled_back
    assert_equal "existing", connection.select_value("SELECT name FROM sal.units WHERE units_id = 9")
  end
end
