require "test_helper"

class OnlineResultTest < ActiveSupport::TestCase
  def result(**values)
    OnlineResult.new({
      "state_of_result" => 2,
      "test_result_id" => 1,
      "result_value" => BigDecimal("0.03"),
      "not_detected" => 1,
      "lod_is_changeable" => 1,
      "reported_lod" => nil,
      "limit_of_reporting" => nil,
      "default_lod" => BigDecimal("0.1")
    }.merge(values.stringify_keys))
  end

  test "LOD uses the recorded override, quote or fixed test definition" do
    row = result(reported_lod: BigDecimal("0.04"), limit_of_reporting: BigDecimal("0.05"))
    assert_equal "<0.04", row.display_value
    assert_equal BigDecimal("0.04"), row.lod

    assert_equal "<0.1", result(limit_of_reporting: BigDecimal("0.05")).display_value
    assert_equal "<0.1", result(reported_lod: BigDecimal("0.04"), lod_is_changeable: 0).display_value
    assert_equal "Not detected", result(default_lod: nil).display_value
  end

  test "indicators, no result and non-detect codes remain distinguishable" do
    assert_equal "Present", result(indicator_name: "Present", result_value: BigDecimal("2")).display_value
    assert_equal ">2.00", result(indicator_name: ">", result_value: BigDecimal("2"), not_detected: 0).display_value
    assert_equal "No numeric result recorded", result(result_value: nil, not_detected: nil).display_value
    assert_equal "Awaiting result", result(test_result_id: nil).display_value
  end

  test "non-detect classification uses the flag or a value strictly below the effective LOD" do
    assert result(result_value: nil, default_lod: nil).non_detected?
    assert result(not_detected: 0, result_value: BigDecimal("0.04"),
                  reported_lod: BigDecimal("0.05")).non_detected?
    refute result(not_detected: 0, result_value: BigDecimal("0.05"),
                  reported_lod: BigDecimal("0.05")).non_detected?
    refute result(not_detected: 0, result_value: BigDecimal("0"), default_lod: nil).non_detected?
    refute result(not_detected: nil, result_value: nil).non_detected?
  end

  test "limits and warning thresholds preserve legacy boundaries" do
    values = { result_value: BigDecimal("10"), minimum: 2, maximum: 12, warning: 10 }
    assert_equal "Warning", result(**values).display_status
    assert_equal "Exceeded", result(**values.merge(result_value: BigDecimal("12.1"))).display_status
    assert_equal "Warning", result(**values.merge(result_value: BigDecimal("12"))).display_status
    assert_nil result(**values.merge(warning: nil)).display_status
  end

  test "legacy missing-number filter and display rules stay distinct" do
    minimum_only = result(result_value: nil, minimum: 2, maximum: nil)
    assert minimum_only.matches_limit_filter?("exceeded")
    assert_nil minimum_only.display_status

    both_limits = result(result_value: nil, minimum: 2, maximum: 12)
    assert both_limits.matches_limit_filter?("exceeded")
    assert_equal "Exceeded (numeric value missing)", both_limits.display_status
    refute result(result_value: nil, minimum: nil).matches_limit_filter?("exceeded")
  end
end
