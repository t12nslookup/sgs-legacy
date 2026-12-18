require "test_helper"

class ApplicationHelperTest < ActionView::TestCase
  test "formats units with the legacy absolute-unit rules and preserves safe scientific notation" do
    item = QuoteItem.new(units_top_id: 1, units_top_name: "mg",
                         units_bottom_id: 2, units_bottom_name: "kg<sup>-1</sup>")
    assert_dom_equal "mg/kg<sup>-1</sup>", analysis_units(item)

    item.units_bottom_name = "ABSOLUTE"
    assert_equal "mg", analysis_units(item)
    item.units_top_name = "Absolute"
    assert_equal "—", analysis_units(item)
    item.units_top_name = nil
    assert_equal "Unknown unit #1", analysis_units(item)
    item.units_top_id = nil
    assert_equal "—", analysis_units(item)
  end
end
