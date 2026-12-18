class ResultsTrendsThresholds
  Assessment = Data.define(:status, :description)
  PRIORITY = { red: 3, amber: 2, unassessed: 1, green: 0 }.freeze

  def initialize(sample_thresholds, selected_thresholds)
    @sample_thresholds = sample_thresholds.group_by do |row|
      row.values_at("job_id", "sample_id", "matrix_id", "testname_id").map(&:to_i)
    end
    @selected_thresholds = selected_thresholds.group_by do |row|
      row.values_at("matrix_id", "testname_id").map(&:to_i)
    end
  end

  def assess(result)
    key = result.values_at("job_id", "sample_id", "matrix_id", "testname_id").map(&:to_i)
    thresholds = @sample_thresholds.fetch(key, []) + @selected_thresholds.fetch(key.last(2), [])
    return Assessment.new(:unassessed, "No matching threshold") if thresholds.empty?
    return Assessment.new(:unassessed, "Non-detect or missing numeric result") if
      result["result_value"].nil? || OnlineResult.new(result).non_detected?

    assessments = thresholds.map { |threshold| assess_threshold(result, threshold) }
    Assessment.new(assessments.max_by { |item| PRIORITY.fetch(item.status) }.status,
                   assessments.map(&:description).uniq.join("; "))
  end

  def self.combine(assessments)
    return Assessment.new(:unassessed, "No result") if assessments.empty?

    Assessment.new(assessments.max_by { |item| PRIORITY.fetch(item.status) }.status,
                   assessments.map(&:description).uniq.join("; "))
  end

  private

  def assess_threshold(result, threshold)
    name = threshold["set_name"].presence || "Unnamed specification"
    minimum, maximum, warning = threshold.values_at("minimum", "maximum", "warning")
    return Assessment.new(:unassessed, "#{name}: no limits") if [ minimum, maximum, warning ].all?(&:nil?)

    value = convert(result, threshold)
    return Assessment.new(:unassessed, "#{name}: units are not comparable") if value.nil?

    inclusive = threshold["source"] == "selected"
    exceeded = (minimum && (inclusive ? value <= minimum : value < minimum)) ||
      (maximum && (inclusive ? value >= maximum : value > maximum))
    status = if exceeded
      :red
    elsif warning && value >= warning
      :amber
    else
      :green
    end
    details = [ ("min #{minimum.to_s('F')}" if minimum), ("warning #{warning.to_s('F')}" if warning),
                ("max #{maximum.to_s('F')}" if maximum) ].compact.join(", ")
    units = if threshold["top_unit_id"].nil? && threshold["bottom_unit_id"].nil? && threshold["source"] == "sample"
      "result units"
    else
      [ threshold["top_units"], threshold["bottom_units"] ].compact.reject { |unit| unit == "ABSOLUTE" }.join("/").presence || "unitless"
    end
    Assessment.new(status, "#{name}: #{status} (#{details}; #{units})")
  end

  def convert(result, threshold)
    value = result["result_value"]
    return value if threshold["source"] == "sample" && threshold["top_unit_id"].nil? && threshold["bottom_unit_id"].nil?

    top = factor(result, threshold, "top")
    bottom = factor(result, threshold, "bottom")
    return if top.nil? || bottom.nil?

    value * top / bottom
  end

  def factor(result, threshold, position)
    source_id = result["#{position}_units_id"]
    target_id = threshold["#{position}_unit_id"]
    return 1.to_d if source_id == target_id ||
      (target_id.nil? && result["#{position}_units"] == "ABSOLUTE")

    source_base = result["#{position}_unit_base"]
    target_base = threshold["#{position}_unit_base"]
    source_multiplier = result["#{position}_unit_multiplier"]
    target_multiplier = threshold["#{position}_unit_multiplier"]
    return if source_base.nil? || source_base != target_base || source_multiplier.nil? ||
      target_multiplier.nil? || source_multiplier <= 0 || target_multiplier <= 0

    source_multiplier / target_multiplier
  end
end
