require "test_helper"

class LegacyLodTest < ActiveSupport::TestCase
  test "formats values using significant figures and the decimal limit" do
    assert_nil LegacyLod.format(nil, 4, 2)
    assert_equal "0.00", LegacyLod.format(0, 4, 2)
    assert_equal "1.24", LegacyLod.format("1.235", 3, 2)
    assert_equal "10.0", LegacyLod.format("9.995", 3, 2)
    assert_equal "12300", LegacyLod.format("12345", 3, 2)
    assert_equal "-1.3", LegacyLod.format("-1.25", 2, 2)
    assert_equal "0.000123", LegacyLod.format("0.0001234", 4, 6)
    assert_equal "0.00", LegacyLod.format("0.001", 4, 2)
    assert_equal "1.20", LegacyLod.format("1.2", nil, nil)
  end

  test "rejects invalid precision" do
    assert_raises(ArgumentError) { LegacyLod.format(1, 0, 2) }
    assert_raises(ArgumentError) { LegacyLod.format(1, 3, -1) }
  end
end
