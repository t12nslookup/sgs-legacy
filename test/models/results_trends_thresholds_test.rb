require "test_helper"

class ResultsTrendsThresholdsTest < ActiveSupport::TestCase
  def result(value: "9", not_detected: 0)
    {
      "job_id" => 1, "sample_id" => 2, "matrix_id" => 3, "testname_id" => 4,
      "result_value" => value&.to_d, "not_detected" => not_detected,
      "top_units_id" => 3, "top_units" => "mg", "top_unit_base" => 2, "top_unit_multiplier" => "0.001".to_d,
      "bottom_units_id" => 2, "bottom_units" => "g", "bottom_unit_base" => 2, "bottom_unit_multiplier" => 1.to_d
    }
  end

  def threshold(source: "sample", minimum: nil, maximum: "10", warning: "8")
    {
      "job_id" => 1, "sample_id" => 2, "matrix_id" => 3, "testname_id" => 4, "set_name" => source,
      "source" => source, "minimum" => minimum&.to_d, "maximum" => maximum&.to_d, "warning" => warning&.to_d
    }
  end

  test "sample thresholds use strict limits and inclusive warning boundaries" do
    thresholds = ResultsTrendsThresholds.new([ threshold ], [])
    assert_equal :green, thresholds.assess(result(value: "7.9")).status
    assert_equal :amber, thresholds.assess(result(value: "8")).status
    assert_equal :amber, thresholds.assess(result(value: "10")).status
    assert_equal :red, thresholds.assess(result(value: "10.1")).status
    below_minimum = ResultsTrendsThresholds.new([ threshold(minimum: "2", maximum: nil, warning: nil) ], [])
    assert_equal :red, below_minimum.assess(result(value: "1.9")).status
    assert_equal :green, below_minimum.assess(result(value: "2")).status
  end

  test "selected trend limits are inclusive and combine with sample specifications" do
    selected = threshold(source: "selected", maximum: "9", warning: nil).merge(
      "top_unit_id" => 3, "bottom_unit_id" => 2
    )
    thresholds = ResultsTrendsThresholds.new([ threshold ], [ selected ])
    assessment = thresholds.assess(result)
    assert_equal :red, assessment.status
    assert_includes assessment.description, "sample: amber"
    assert_includes assessment.description, "selected: red"
    assert_equal :red, ResultsTrendsThresholds.combine([ assessment, thresholds.assess(result(value: "8")) ]).status
  end

  test "compatible base units are converted before comparison" do
    selected = threshold(source: "selected", maximum: "9000", warning: nil).merge(
      "top_unit_id" => 4, "top_unit_base" => 2, "top_unit_multiplier" => "0.000001".to_d,
      "bottom_unit_id" => 2
    )
    assert_equal :red, ResultsTrendsThresholds.new([], [ selected ]).assess(result).status
    selected["top_unit_base"] = 99
    assessment = ResultsTrendsThresholds.new([], [ selected ]).assess(result)
    assert_equal :unassessed, assessment.status
    assert_includes assessment.description, "units are not comparable"
  end

  test "missing thresholds, non-detects and uncomparable mixed specifications are not green" do
    assert_equal :unassessed, ResultsTrendsThresholds.new([], []).assess(result).status
    assert_equal :unassessed, ResultsTrendsThresholds.new([ threshold ], []).assess(result(not_detected: 1)).status
    incompatible = threshold(source: "selected").merge("top_unit_id" => 7, "bottom_unit_id" => 2)
    assert_equal :unassessed, ResultsTrendsThresholds.new([ threshold(warning: nil) ], [ incompatible ]).assess(result).status
    assert_equal :amber, ResultsTrendsThresholds.new([ threshold ], [ incompatible ]).assess(result).status
  end
end
