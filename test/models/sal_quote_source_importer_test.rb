require "test_helper"
require_relative "../../lib/sal_quote_source_importer"

class SalQuoteSourceImporterTest < ActiveSupport::TestCase
  class Source
    attr_reader :statements, :rolled_back, :bindings
    attr_accessor :mismatched_table

    class Cursor
      def initialize(columns, rows, bindings)
        @columns = columns.map(&:upcase)
        @rows = rows
        @bindings = bindings
      end

      def bind_param(name, value) = @bindings[name] = value
      def exec; end
      def close; end
      def get_col_names = @columns
      def fetch = @rows.shift
    end

    def initialize(connection, rows)
      @connection = connection
      @rows = rows
      @statements = []
      @bindings = {}
    end

    def exec(sql) = @statements << sql

    def parse(sql)
      @statements << sql
      table = SalQuoteSourceImporter::QUERIES.find { |_, query| sql.start_with?(query.split(" WHERE ").first) }&.first
      raise "Unexpected SQL" unless table

      columns = @connection.columns("sal.#{table.downcase}").map(&:name)
      columns << "unexpected" if table == mismatched_table
      rows = @rows.fetch(table, []).map { |values| columns.map { |column| values[column] } }
      Cursor.new(columns, rows, @bindings)
    end

    def rollback = @rolled_back = true
  end

  def source_rows
    {
      "QUOTES" => [ { "quote_id" => 1, "current_attempt" => 11, "creation_date" => Time.utc(2024, 1, 1),
                      "cntct_contact_id" => 2, "contact_view_id" => 3 } ],
      "ATTEMPTS" => [
        { "attempt_id" => 10, "quoter" => "Tester", "accessed_time" => Time.utc(2024, 1, 2),
          "current_state" => 1, "quote_quote_id" => 1, "issue_number" => 1, "incremental_quote" => 0 },
        { "attempt_id" => 11, "quoter" => "Tester", "accessed_time" => Time.utc(2024, 1, 3),
          "current_state" => 1, "quote_quote_id" => 1, "issue_number" => 2, "incremental_quote" => 0 }
      ],
      "QUOTEGROUP" => [
        { "quotegroup_id" => 20, "group_name" => "Group", "attempt_attempt_id" => 10, "matrix_matrix_id" => 4,
          "sort_order" => 0, "created_by" => 2 },
        { "quotegroup_id" => 21, "group_name" => "Old group", "attempt_attempt_id" => 10, "matrix_matrix_id" => 4,
          "sort_order" => 1, "created_by" => 2, "parent_quotegroup" => 20, "expired" => Time.utc(2024, 2, 1) }
      ],
      "QUOTE_ITEMS" => [ { "item_id" => 30, "quote_price" => BigDecimal("123.456789"),
                           "expired" => 1, "attempt_attempt_id" => 10, "quotegroup_quotegroup_id" => 21,
                           "hidden" => 0, "quote_price_old" => BigDecimal("123.456788") } ],
      "PRICEBREAK" => [ { "pricebreak_id" => 40, "quotegroup_quotegroup_id" => 21, "expired" => 1,
                          "breaklevel" => 5, "rate" => BigDecimal("12.5") } ],
      "STANDARD_TURN_AROUNDS" => [ { "std_turn_id" => 50, "turnaround_days" => 3, "surcharge" => 25,
                                    "date_created" => Time.utc(2024, 1, 1), "who_created" => "Tester",
                                    "expired" => 1, "default_turnaround" => 0 } ],
      "TURN_AROUND" => [ { "turn_id" => 60, "stdturn_std_turn_id" => 50, "expired" => 1,
                           "attempt_attempt_id" => 10 } ]
    }
  end

  test "imports complete selected quote issues including expired rows and cyclic keys" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    source = Source.new(connection, source_rows)

    counts = SalQuoteSourceImporter.new(source, connection).import!([ 1 ])
    connection.execute("SET CONSTRAINTS quote_attempt_fk IMMEDIATE")
    assert_equal 2, counts.fetch("ATTEMPTS")
    assert_equal 2, counts.fetch("QUOTEGROUP")
    assert_equal "SET TRANSACTION READ ONLY", source.statements.first
    assert source.rolled_back
    assert_equal 1, source.bindings.fetch(":id0")
    assert(source.statements.grep(/SELECT/).none? { |sql| sql.match?(/expired\s*=/i) })

    row = connection.select_one(<<~SQL)
      SELECT q.current_attempt, g.expired, i.expired AS item_expired, i.quote_price, i.quote_price_old, p.rate
        FROM sal.quotes q JOIN sal.attempts a ON a.quote_quote_id = q.quote_id
        JOIN sal.quotegroup g ON g.attempt_attempt_id = a.attempt_id
        JOIN sal.quote_items i ON i.quotegroup_quotegroup_id = g.quotegroup_id
        JOIN sal.pricebreak p ON p.quotegroup_quotegroup_id = g.quotegroup_id
    SQL
    assert_equal 11, row.fetch("current_attempt").to_i
    assert_equal Time.utc(2024, 2, 1), row.fetch("expired")
    assert_equal 1, row.fetch("item_expired").to_i
    assert_equal BigDecimal("123.456789"), row.fetch("quote_price")
    assert_equal BigDecimal("123.456788"), row.fetch("quote_price_old")
    assert_equal BigDecimal("12.5"), row.fetch("rate")
    quote = Sal::Quote.find(1)
    assert_equal 2, quote.attempts.count
    assert_equal 11, quote.current_attempt_record.id.to_i
    assert_equal 1, Sal::QuoteGroup.find(21).quote_items.count
    assert_raises(ActiveRecord::ReadOnlyRecord) { quote.update!(job_number: 1) }
  end

  test "rolls back all quote tables when a later table differs" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    source = Source.new(connection, source_rows)
    source.mismatched_table = "QUOTE_ITEMS"

    assert_raises(RuntimeError) { SalQuoteSourceImporter.new(source, connection).import!([ 1 ]) }
    assert source.rolled_back
    assert_equal 0, connection.select_value("SELECT COUNT(*) FROM sal.quotes")
    assert_equal 0, connection.select_value("SELECT COUNT(*) FROM sal.quotegroup")
  end

  test "rejects missing quotes and invalid identifiers" do
    connection = ActiveRecord::Base.connection
    source = Source.new(connection, {})
    assert_raises(RuntimeError) { SalQuoteSourceImporter.new(source, connection).import!([ 1 ]) }
    assert source.rolled_back
    assert_equal 0, connection.select_value("SELECT COUNT(*) FROM sal.quotes")
    assert_raises(ArgumentError) { SalQuoteSourceImporter.new(source, connection).import!([ "1" ]) }
    assert_raises(ArgumentError) { SalQuoteSourceImporter.new(source, connection).import!([]) }
  end

  test "refuses to overwrite source rows" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.quotes (quote_id, creation_date, cntct_contact_id, contact_view_id) VALUES (1, '2024-01-01', 2, 3)")
    source = Source.new(connection, {})
    assert_raises(RuntimeError) { SalQuoteSourceImporter.new(source, connection).import!([ 1 ]) }
    assert source.rolled_back
    assert_equal 1, connection.select_value("SELECT COUNT(*) FROM sal.quotes")
  end

  test "append merges identical source rows and rejects changed rows" do
    connection = ActiveRecord::Base.connection
    connection.execute("INSERT INTO sal.matrix (matrix_id, matrix_name, expired, actioner, when_created) VALUES (4, 'Water', 0, 'Tester', '2024-01-01')")
    SalQuoteSourceImporter.new(Source.new(connection, source_rows), connection).import!([ 1 ])
    SalQuoteSourceImporter.new(Source.new(connection, source_rows), connection).import!([ 1 ], append: true)
    assert_equal 1, connection.select_value("SELECT COUNT(*) FROM sal.quotes")
    assert_equal 2, connection.select_value("SELECT COUNT(*) FROM sal.attempts")

    changed = source_rows
    changed["QUOTES"] << { "quote_id" => 2, "creation_date" => Time.utc(2024, 1, 1),
                           "cntct_contact_id" => 2, "contact_view_id" => 3 }
    changed["QUOTE_ITEMS"].first["quote_price"] = BigDecimal("999")
    assert_raises(RuntimeError) { SalQuoteSourceImporter.new(Source.new(connection, changed), connection).import!([ 1, 2 ], append: true) }
    assert_equal 1, connection.select_value("SELECT COUNT(*) FROM sal.quotes")
    assert_equal BigDecimal("123.456789"), connection.select_value("SELECT quote_price FROM sal.quote_items WHERE item_id = 30")
  end
end
