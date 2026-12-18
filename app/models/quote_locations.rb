# Where each quoted analysis is performed: the laboratory branch of the item's product,
# grouped by how the work is arranged (this lab, within group, subcontracted, customer supplied).
class QuoteLocations
  Location = Struct.new(:arrangement, :company, :address, :postcode, :group_lab, :analyses, keyword_init: true)

  ROWS_SQL = <<~SQL.squish.freeze
    SELECT i.item_id, COALESCE(i.subcontracted, 1) AS subcontract_type_id, co.name AS company, lab.address, lab.postcode,
           EXISTS (SELECT 1 FROM sal.company_to_group cg
                   JOIN sal.company_group g ON g.group_id = cg.group_group_id AND g.expired = 0 AND g.our_group = 1
                   WHERE cg.company_company_id = co.company_id AND cg.when_expired IS NULL) AS group_lab
      FROM sal.quote_items i
      JOIN sal.product p ON p.product_id = i.product_product_id
      JOIN sal.contacts c ON c.contact_id = p.cntct_contact_id
      JOIN sal.company_branches b ON b.branch_id = c.com_branch_id
      JOIN sal.company_branches lab ON lab.branch_id = b.branch_view_id
      JOIN sal.companies co ON co.company_id = lab.cmpny_company_id
     WHERE i.item_id IN (?)
  SQL

  def initialize(items)
    @items = items.index_by(&:id)
  end

  def call
    return [] if @items.empty?

    rows = Sal::QuoteItem.connection.select_all(Sal::QuoteItem.sanitize_sql([ ROWS_SQL, @items.keys ])).to_a
    names = Sal::SubcontractType.pluck(:subcontracttype_id, :name).to_h { |id, name| [ id.to_i, name ] }
    rows.group_by { |row| row.values_at("subcontract_type_id", "company", "address", "postcode", "group_lab") }
        .map { |(type_id, company, address, postcode, group_lab), group| build(names[type_id.to_i], company, address, postcode, group_lab, group) }
        .sort_by { |location| [ location.arrangement, location.company.to_s, location.address.to_s ] }
  end

  private

  def build(arrangement, company, address, postcode, group_lab, rows)
    analyses = rows.filter_map { |row| @items[row["item_id"].to_i]&.analysis }.uniq.sort
    Location.new(arrangement: arrangement.to_s, company: company, address: address, postcode: postcode,
                 group_lab: group_lab, analyses: analyses)
  end
end
