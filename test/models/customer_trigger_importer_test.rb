require "test_helper"
require_relative "../../lib/customer_trigger_importer"

class CustomerTriggerImporterTest < ActiveSupport::TestCase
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

    def initialize(connection, maximum: 10)
      @connection = connection
      @maximum = maximum
      @statements = []
    end

    def exec(statement) = @statements << statement
    def rollback = @rolled_back = true

    def parse(sql)
      @statements << sql
      return Cursor.new([], [ [ 1 ] ]) if sql.start_with?("SELECT COUNT(*)")

      table = CustomerTriggerImporter::QUERIES.key(sql)
      raise "Unexpected SQL" unless table

      columns = @connection.columns(table).map(&:name)
      data = if table == "sal_client.trigger_sets"
        { "id" => 10, "company_id" => 1, "name" => "Specification", "expired" => 0 }
      else
        { "id" => 20, "trigger_set_id" => 10, "testname_id" => 2, "matrix_id" => 3, "max" => @maximum, "expired" => 0 }
      end
      Cursor.new(columns, [ columns.map { |column| data[column] } ])
    end
  end

  setup do
    @connection = ActiveRecord::Base.connection
    @connection.execute("INSERT INTO sal.companies (company_id, name, expired, createdby, dont_email_invoices, credit_review_date, credit_check_status_id) VALUES (1, 'Customer', 0, 'Tester', 0, '2024-01-01', 1)")
  end

  test "imports customer trigger sets and values in a read-only source transaction" do
    source = Source.new(@connection)
    CustomerTriggerImporter.new(source, @connection).import!(1)
    assert_equal 1, @connection.select_value("SELECT COUNT(*) FROM public.customer_trigger_imports WHERE company_id = 1")
    assert_equal 10, @connection.select_value("SELECT max FROM sal_client.trigger_values WHERE id = 20")
    assert_equal "SET TRANSACTION READ ONLY", source.statements.first
    assert source.rolled_back
    assert_raises(RuntimeError) { CustomerTriggerImporter.new(source, @connection).import!(1) }
  end

  test "rolls back without a checkpoint when existing source values conflict" do
    @connection.execute("INSERT INTO sal_client.trigger_sets (id, company_id, name, expired) VALUES (10, 1, 'Specification', 0)")
    @connection.execute("INSERT INTO sal_client.trigger_values (id, trigger_set_id, testname_id, matrix_id, max, expired) VALUES (20, 10, 2, 3, 5, 0)")
    source = Source.new(@connection)
    assert_raises(RuntimeError) { CustomerTriggerImporter.new(source, @connection).import!(1) }
    assert_equal 5, @connection.select_value("SELECT max FROM sal_client.trigger_values WHERE id = 20")
    assert_equal 0, @connection.select_value("SELECT COUNT(*) FROM public.customer_trigger_imports")
    assert source.rolled_back
  end
end
