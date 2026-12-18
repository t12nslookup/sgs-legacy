class OnlineResult
  attr_reader :data

  def initialize(data)
    @data = data
  end

  def [](key)
    data[key.to_s]
  end

  def lod
    reported = self[:reported_lod]
    quoted = self[:limit_of_reporting]
    default = self[:default_lod]
    return reported if self[:lod_is_changeable] == 1 && !reported.nil?
    return default if reported.nil? && quoted.nil?

    values = [ quoted || 0, default || 0 ]
    values << (reported || 0) unless self[:lod_is_changeable] == 1
    values.max
  end

  def non_detected?
    number = self[:result_value]
    limit = lod
    self[:not_detected] == 1 || (!number.nil? && !limit.nil? && number < limit)
  end

  def display_value
    indicator = self[:indicator_name]
    return indicator if indicator.present? && indicator != ">"
    return "Awaiting result" if self[:test_result_id].nil?

    number = self[:result_value]
    value = if self[:not_detected] == 1 || number == 0
      lod.nil? ? "Not detected" : "<#{decimal(lod)}"
    elsif number.nil?
      "No numeric result recorded"
    elsif lod && number < lod
      "<#{decimal(lod)}"
    else
      LegacyLod.format(number, self[:significant_figures]&.to_i, self[:maximum_decimal_places]&.to_i)
    end
    indicator == ">" ? ">#{value}" : value
  end

  def display_status
    value = self[:result_value]
    min = self[:minimum]
    max = self[:maximum]
    exceeded = if min && max
      value.nil? || value < min || value > max
    elsif max
      value && value > max
    elsif min
      value && value < min
    end
    return value.nil? ? "Exceeded (numeric value missing)" : "Exceeded" if exceeded
    "Warning" if value && self[:warning] && value >= self[:warning]
  end

  def matches_limit_filter?(filter)
    return true if filter == "all"

    value = self[:result_value]
    min = self[:minimum]
    max = self[:maximum]
    exceeded = (value && max && value > max) || (value && min && value < min) ||
      (value.nil? && min && min > 0)
    warning = value && self[:warning] && value >= self[:warning] && (max.nil? || value < max)
    exceeded || (filter == "warnings" && warning)
  end

  def decimal(value)
    value.is_a?(BigDecimal) ? value.to_s("F") : value.to_s
  end
end
