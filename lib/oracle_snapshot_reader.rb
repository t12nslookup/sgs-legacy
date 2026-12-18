module OracleSnapshotReader
  TEST_DETAILS_SQL = <<~SQL.freeze
    test.test_id AS test_definition_id, tn.test_and_name_id, n.testname_id AS test_name_id,
    tn.limit_of_reporting AS lod_override, test.default_lod,
    NVL(tn.limit_of_reporting, test.default_lod) AS lod,
    tn.reporting_units_top AS units_top_override_id, test.default_lod_units_top AS units_top_default_id,
    tn.reporting_units_bottom AS units_bottom_override_id, test.default_lod_units_bottom AS units_bottom_default_id,
    NVL(tn.reporting_units_top, test.default_lod_units_top) AS units_top_id,
    NVL(tn.reporting_units_bottom, test.default_lod_units_bottom) AS units_bottom_id,
    units_top.name AS units_top_name, units_bottom.name AS units_bottom_name,
    NVL(test.significant_figures, 4) AS significant_figures,
    NVL(test.maximum_decimal_places, 2) AS maximum_decimal_places
  SQL

  TEST_UNITS_SQL = <<~SQL.freeze
    LEFT JOIN sal.units units_top ON units_top.units_id = NVL(tn.reporting_units_top, test.default_lod_units_top)
    LEFT JOIN sal.units units_bottom ON units_bottom.units_id = NVL(tn.reporting_units_bottom, test.default_lod_units_bottom)
  SQL

  private

  def save_customer!(header)
    name = header.delete("customer_name")
    id = header["customer_id"]
    raise "Customer name and ID must both be present" if id.present? != name.present?
    return if id.nil?

    ArchiveCustomer.upsert({ company_id: id, name: name }, unique_by: :company_id)
  end

  def select_rows(sql, id)
    cursor = @oracle.parse(sql)
    cursor.bind_param(":attempt_id", id)
    cursor.exec
    rows = []
    while (row = cursor.fetch_hash)
      rows << row.transform_keys(&:downcase)
    end
    rows
  ensure
    cursor&.close
  end
end
