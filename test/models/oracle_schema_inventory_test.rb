require "test_helper"
require_relative "../support/fake_oracle"
require_relative "../../lib/oracle_schema_inventory"

class OracleSchemaInventoryTest < ActiveSupport::TestCase
  test "collects dictionary metadata in one read-only transaction" do
    rows = OracleSchemaInventory::QUERIES.values.to_h { |sql| [ sql, [] ] }
    rows[OracleSchemaInventory::QUERIES.fetch(:columns)] = [
      { "OWNER" => "SAL", "TABLE_NAME" => "TESTS_AND_NAMES", "COLUMN_NAME" => "TEST_TEST_ID",
        "COLUMN_ID" => BigDecimal("3"), "LAST_ANALYZED" => Time.utc(2024, 1, 1) }
    ]
    oracle = FakeOracle.new(rows)

    inventory = OracleSchemaInventory.new(oracle).collect

    assert_equal %w[SAL SAL_CLIENT SALDATA SALTEST], inventory[:schemas]
    assert_equal "TEST_TEST_ID", inventory[:sections][:columns].first["column_name"]
    assert_equal 3, inventory[:sections][:columns].first["column_id"]
    assert_equal "2024-01-01T00:00:00Z", inventory[:sections][:columns].first["last_analyzed"]
    assert_equal "SET TRANSACTION READ ONLY", oracle.statements.first
    assert_equal OracleSchemaInventory::QUERIES.values, oracle.statements.drop(1)
    assert oracle.rolled_back
  end

  test "rolls back and surfaces metadata errors" do
    oracle = FakeOracle.new({})
    assert_raises(KeyError) { OracleSchemaInventory.new(oracle).collect }
    assert oracle.rolled_back
  end
end
