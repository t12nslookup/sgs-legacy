# Per-sample reception details shown on the original job sheet: sample number, customer reference,
# condition, storage and every sample attribute (leachates show their parent sample's).
class JobSampleDetails
  Row = Struct.new(:reference, :condition, :on_hold, :storage, :attributes, keyword_init: true)

  SAMPLE_SQL = <<~SQL.squish.freeze
    SELECT s.sample_id, COALESCE(parent.customer_ref, s.customer_ref) AS reference, s.condition_of_sample AS condition,
           s.on_hold, CONCAT_WS(' ', st.storage_text, s.storage_x, s.storage_y) AS storage
      FROM sal.samples s
      LEFT JOIN sal.samples parent ON parent.sample_id = s.leachate_parent
      LEFT JOIN sal.sample_storage st ON st.storage_id = s.storage
     WHERE s.sample_id IN (?)
  SQL

  ATTRIBUTE_SQL = <<~SQL.squish.freeze
    SELECT s.sample_id, bf.name, sa.value
      FROM sal.samples s
      JOIN sal.sampleattribute sa ON sa.sample_sample_id = COALESCE(s.leachate_parent, s.sample_id) AND sa.expired = 0
      JOIN sal.barcodefield bf ON bf.barcodefield_id = sa.barcodefield_barcodefield_id AND bf.editable = 1
     WHERE s.sample_id IN (?)
     ORDER BY bf.name, sa.sampleattribute_id
  SQL

  def initialize(sample_ids)
    @ids = sample_ids.compact.map(&:to_i)
  end

  def rows
    @rows ||= load_rows
  end

  # Attribute names in use, so the table shows only columns that have data.
  def attribute_names
    rows.values.flat_map { |row| row.attributes.keys }.uniq.sort
  end

  private

  def load_rows
    return {} if @ids.empty?

    attributes = Hash.new { |hash, id| hash[id] = Hash.new { |names, name| names[name] = [] } }
    select(ATTRIBUTE_SQL).each do |row|
      value = row["value"].to_s.strip
      attributes[row["sample_id"].to_i][row["name"]] << value if value.present?
    end
    select(SAMPLE_SQL).to_h do |row|
      id = row["sample_id"].to_i
      [ id, Row.new(reference: row["reference"], condition: row["condition"], on_hold: row["on_hold"].to_i == 1,
                    storage: row["storage"], attributes: attributes[id].transform_values { |values| values.uniq.join(", ") }) ]
    end
  end

  def select(sql) = Sal::Sample.connection.select_all(Sal::Sample.sanitize_sql([ sql, @ids ])).to_a
end
