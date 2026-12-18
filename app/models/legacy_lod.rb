class LegacyLod
  def self.format(value, significant_figures, maximum_decimal_places)
    return nil if value.nil?

    figures = significant_figures || 4
    decimals = maximum_decimal_places || 2
    raise ArgumentError, "Invalid LOD precision" if figures <= 0 || decimals < 0

    number = BigDecimal(value.to_s)
    return fixed_zero(decimals) if number.zero?

    loop do
      places = [ figures - number.abs.exponent, decimals ].min
      rounded = number.round(places, BigDecimal::ROUND_HALF_UP)
      return fixed_zero(decimals) if rounded.zero?

      before = [ rounded.abs.exponent, 1 ].max
      if before + decimals < figures
        figures = before + decimals
        next
      end

      places = [ [ figures - rounded.abs.exponent, 0 ].max, decimals ].min
      integer, fraction = rounded.abs.to_s("F").split(".")
      result = places.zero? ? integer : "#{integer}.#{fraction.to_s.ljust(places, '0')[0, places]}"
      return rounded.negative? ? "-#{result}" : result
    end
  end

  def self.fixed_zero(decimals)
    decimals.zero? ? "0" : "0.#{"0" * decimals}"
  end
  private_class_method :fixed_zero
end
