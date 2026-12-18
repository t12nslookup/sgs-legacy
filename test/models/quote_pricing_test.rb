require "test_helper"

class QuotePricingTest < ActiveSupport::TestCase
  setup do
    @quote = QuoteSnapshot.create!(id: 1, quote_id: 1, extracted_at: Time.current)
    @group = @quote.quote_groups.create!(
      id: 2, matrix_id: 1, direct_price: "10.015", expected_no_of_samples: 5, quoteitem_count: 2
    )
    @quote.quote_groups.create!(id: 3, parent_group_id: 2, direct_price: "3.015")
    @group.quote_price_breaks.create!(id: 1, break_level: 3, rate: 10)
    @group.quote_price_breaks.create!(id: 2, break_level: 5, rate: 5)
    @group.quote_price_breaks.create!(id: 3, break_level: 6, rate: 50)
    @pricing = QuotePricing.new(@quote.quote_groups.includes(:quote_price_breaks))
  end

  test "sums nested group prices, applies the greatest eligible discount and rounds before multiplying" do
    assert_equal BigDecimal("13.03"), @pricing.base_price(@group)
    assert_equal BigDecimal("10"), @pricing.discount(@group)
    assert_equal BigDecimal("11.73"), @pricing.unit_price(@group)
    assert_equal BigDecimal("58.65"), @pricing.total
  end

  test "does not apply discounts or totals when expected sample count is missing" do
    @group.expected_no_of_samples = nil
    pricing = QuotePricing.new([ @group ])
    assert_equal BigDecimal("0"), pricing.discount(@group)
    assert_equal BigDecimal("0"), pricing.group_total(@group)
  end

  test "detects cyclic group references" do
    child = @quote.quote_groups.find(3)
    @group.parent_group_id = 3
    assert_raises(RuntimeError) { QuotePricing.new([ @group, child ]).base_price(@group) }
  end

  test "does not include a root group without a matching matrix in the displayed total" do
    @group.matrix_id = nil
    assert_equal 0, QuotePricing.new([ @group ]).total
  end
end
