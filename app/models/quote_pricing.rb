class QuotePricing
  def initialize(groups, direct_prices: nil, price_breaks: nil, item_prices: nil)
    @groups = groups.to_a
    @children = @groups.group_by(&:parent_group_id)
    @base_prices = {}
    @direct_prices = direct_prices
    @price_breaks = price_breaks
    @item_prices = item_prices
  end

  def base_price(group, visiting = [])
    raise "Circular quote group hierarchy at #{group.id}" if visiting.include?(group.id)
    direct_price = @direct_prices ? @direct_prices.fetch(group.id, BigDecimal("0")) : group.direct_price
    raise "Missing direct price for quote group #{group.id}; reimport the quote" if direct_price.nil?

    @base_prices[group.id] ||= direct_price +
      @children.fetch(group.id, []).sum(BigDecimal("0")) { |child| base_price(child, visiting + [ group.id ]) }
  end

  def discount(group)
    return BigDecimal("0") if group.expected_no_of_samples.nil?

    rates = price_breaks(group).filter_map do |price_break|
      price_break.rate if price_break.break_level && price_break.break_level <= group.expected_no_of_samples
    end

    [ BigDecimal("0"), *rates ].max
  end

  def price_breaks(group)
    @price_breaks ? @price_breaks.fetch(group.id) : group.quote_price_breaks
  end

  def item_price(item)
    @item_prices ? @item_prices.fetch(item.id) : item.quote_price
  end

  def unit_price(group, amount = base_price(group))
    return if amount.nil?

    (amount * (100 - discount(group)) / 100).round(2, :half_up)
  end

  def price_at_rate(amount, rate)
    return if amount.nil? || rate.nil?

    amount * (100 - rate) / 100
  end

  def group_total(group)
    unit_price(group) * (group.expected_no_of_samples || 0)
  end

  def total
    @children.fetch(nil, []).select { |group| group.matrix_id && group.quoteitem_count.to_i > 1 }
      .sum(BigDecimal("0")) { |group| group_total(group) }
  end
end
