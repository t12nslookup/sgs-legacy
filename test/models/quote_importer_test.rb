require "test_helper"
require_relative "../support/fake_oracle"

class QuoteImporterTest < ActiveSupport::TestCase
  def data
    {
      QuoteImporter::HEADER_SQL => [ { "ID" => 1, "QUOTE_ID" => 12, "ISSUE_NUMBER" => 1, "CLIENT_COMPANY" => "Example",
        "CUSTOMER_ID" => 40, "CUSTOMER_NAME" => "Example", "CUSTOMER_BRANCH_ID" => 41,
        "SOURCE_ATTEMPT_STATE_ID" => 50, "SOURCE_STATE_CODE" => 9, "SOURCE_STATE_NAME" => "Expired",
        "SOURCE_CURRENT_ATTEMPT_ID" => 2 } ],
      QuoteImporter::GROUPS_SQL => [ { "ID" => 2, "QUOTE_SNAPSHOT_ID" => 1, "MATRIX_NAME" => "Water" } ],
      QuoteImporter::ITEMS_SQL => [ { "ID" => 3, "QUOTE_GROUP_ID" => 2, "ANALYSIS" => "Lead",
        "TEST_DEFINITION_ID" => 10, "TEST_AND_NAME_ID" => 11, "TEST_NAME_ID" => 12,
        "LOD_OVERRIDE" => BigDecimal("0.1"), "DEFAULT_LOD" => BigDecimal("0.2"),
        "LOD" => BigDecimal("0.1"), "UNITS_TOP_OVERRIDE_ID" => 13, "UNITS_TOP_DEFAULT_ID" => 14,
        "UNITS_TOP_ID" => 13, "UNITS_TOP_NAME" => "mg", "SIGNIFICANT_FIGURES" => 3,
        "MAXIMUM_DECIMAL_PLACES" => 2, "ACCREDITATION_ID" => 15, "ACCREDITATION" => "UKAS",
        "ACCREDITATION_REPORTCODE" => "U", "SUBCONTRACT_REPORTCODE" => "S" } ],
      QuoteImporter::DIRECT_PRICES_SQL => [ { "ID" => 2, "DIRECT_PRICE" => 25 } ],
      QuoteImporter::PRICE_BREAKS_SQL => [],
      QuoteImporter::TURNAROUNDS_SQL => []
    }
  end

  test "imports one consistent snapshot and replaces it on reimport" do
    oracle = FakeOracle.new(data)
    assert_equal [ 1, 1 ], QuoteImporter.new(oracle).import!(1)
    assert_equal "Lead", QuoteSnapshot.find(1).quote_groups.first.quote_items.first.analysis
    item = QuoteItem.find(3)
    assert QuoteSnapshot.find(1).analysis_details_imported?
    assert QuoteSnapshot.find(1).accreditation_imported?
    assert_equal 40, QuoteSnapshot.find(1).customer_id
    assert_equal [ 50, 9, "Expired", 2 ], QuoteSnapshot.find(1).attributes.values_at(
      "source_attempt_state_id", "source_state_code", "source_state_name", "source_current_attempt_id"
    )
    assert_equal "Example", ArchiveCustomer.find(40).name
    assert_equal 10, item.test_definition_id
    assert_equal BigDecimal("0.1"), item.lod
    assert_equal BigDecimal("0.2"), item.default_lod
    assert_equal 13, item.units_top_id
    assert_equal "U", item.accreditation_reportcode
    assert_equal "S", item.subcontract_reportcode
    assert_equal "SET TRANSACTION READ ONLY", oracle.statements.first
    assert oracle.rolled_back

    changed = data
    changed[QuoteImporter::ITEMS_SQL] = []
    QuoteImporter.new(FakeOracle.new(changed)).import!(1)
    assert_equal 1, QuoteSnapshot.count
    assert_equal 0, QuoteItem.count
  end

  test "missing Oracle quote does not replace existing data" do
    QuoteSnapshot.create!(id: 1, quote_id: 12, extracted_at: Time.current)
    oracle = FakeOracle.new(QuoteImporter::HEADER_SQL => [])
    assert_raises(RuntimeError) { QuoteImporter.new(oracle).import!(1) }
    assert QuoteSnapshot.exists?(1)
    assert oracle.rolled_back
  end

  test "failed local import rolls back the previous snapshot" do
    QuoteImporter.new(FakeOracle.new(data)).import!(1)
    invalid = data
    invalid[QuoteImporter::HEADER_SQL].first["CLIENT_COMPANY"] = "Changed"
    invalid[QuoteImporter::HEADER_SQL].first["CUSTOMER_NAME"] = "Changed"
    invalid[QuoteImporter::ITEMS_SQL].first["QUOTE_GROUP_ID"] = 999
    assert_raises(ActiveRecord::RecordInvalid) { QuoteImporter.new(FakeOracle.new(invalid)).import!(1) }
    assert_equal "Example", QuoteSnapshot.find(1).client_company
    assert_equal "Example", ArchiveCustomer.find(40).name
    assert_equal "Lead", QuoteSnapshot.find(1).quote_groups.first.quote_items.first.analysis
  end
end
