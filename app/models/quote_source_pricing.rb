class QuoteSourcePricing
  GROUP_FIELDS = {
    matrix_id: :matrix_matrix_id,
    parent_group_id: :parent_quotegroup,
    group_name: :group_name,
    group_comment: :group_comment,
    sort_order: :sort_order,
    expected_no_of_samples: :expected_no_of_samples,
    quote_as_group: :quote_as_group,
    expand_inline: :expand_inline,
    quoteitem_count: :quoteitem_count
  }.freeze

  attr_reader :reason

  def initialize(attempt, groups)
    @attempt = attempt
    @groups = groups
  end

  def build
    return incomplete("source quote issue was not imported") unless @attempt

    source_groups = @attempt.quote_groups.where(expired: nil).where("sort_order >= 0").includes(:price_breaks).to_a
    groups_by_id = source_groups.index_by { |group| group.id.to_i }
    return incomplete("the source groups differ from the copied quote") unless groups_match?(groups_by_id)

    group_ids = groups_by_id.keys
    items = Sal::QuoteItem.joins(test_and_name: :test_name)
                          .where(quotegroup_quotegroup_id: group_ids, expired: 0)
                          .where("sal.quote_items.position >= 0")
                          .where.not("sal.testnames.full_test_name" => "Group Placeholder")
    visible_items = items.where(trigger_level: nil)
                         .select(:item_id, :quote_price, :position, :quotegroup_quotegroup_id, :testnname_test_and_name_id)
                         .to_a.index_by { |item| item.id.to_i }
    return incomplete("the source analyses differ from the copied quote") unless items_match?(visible_items)

    direct_prices = items.group(:quotegroup_quotegroup_id).sum(:quote_price).transform_keys(&:to_i)
    price_breaks = groups_by_id.transform_values { |group| group.price_breaks.select { |price_break| price_break.expired == 0 } }
    item_prices = visible_items.transform_values(&:quote_price)
    QuotePricing.new(@groups, direct_prices: direct_prices, price_breaks: price_breaks, item_prices: item_prices)
  end

  private

  def groups_match?(source_groups)
    return false unless source_groups.keys.sort == @groups.map(&:id).sort

    @groups.all? do |group|
      source = source_groups.fetch(group.id)
      GROUP_FIELDS.all? { |snapshot_field, source_field| group.public_send(snapshot_field) == source.public_send(source_field) }
    end
  end

  def items_match?(source_items)
    snapshots = @groups.flat_map(&:quote_items)
    return false unless source_items.keys.sort == snapshots.map(&:id).sort

    snapshots.all? do |item|
      source = source_items.fetch(item.id)
      item.quote_group_id == source.quotegroup_quotegroup_id &&
        item.test_and_name_id == source.testnname_test_and_name_id &&
        item.position == source.position
    end
  end

  def incomplete(reason)
    @reason = reason
    nil
  end
end
