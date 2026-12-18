require "bigdecimal"
require "date"
require "pg"

class SalSourceCopy
  def self.copy!(cursor, connection, table)
    target_columns = connection.columns(table).map(&:name)
    source_columns = cursor.get_col_names.map { |name| target_columns.include?(name) ? name : name.downcase }
    raise "Column mismatch for #{table}; refusing to import" unless source_columns == target_columns

    encoder = PG::TextEncoder::CopyRow.new
    count = 0
    raw = connection.raw_connection
    raw.copy_data("COPY #{table} FROM STDIN") do
      while (row = cursor.fetch)
        raw.put_copy_data(encoder.encode(row.map { |value| copy_value(value) }))
        count += 1
      end
    end
    actual = connection.select_value("SELECT COUNT(*) FROM #{table}").to_i
    raise "Row count mismatch for #{table}: copied #{count}, found #{actual}" unless actual == count

    count
  end

  def self.merge!(cursor, connection, table, stage:, update: false)
    key = connection.primary_key(table)
    raise "Expected a single primary key for #{table}" unless key.is_a?(String)

    quoted_table = connection.quote_table_name(table)
    quoted_stage = connection.quote_table_name(stage)
    temp_stage = "pg_temp.#{quoted_stage}"
    quoted_key = connection.quote_column_name(key)
    connection.execute("CREATE TEMP TABLE #{quoted_stage} (LIKE #{quoted_table}) ON COMMIT DROP")
    count = copy!(cursor, connection, "pg_temp.#{stage}")
    conflict = connection.select_value(<<~SQL)
      SELECT EXISTS (
        SELECT 1 FROM #{quoted_table} existing JOIN #{temp_stage} imported ON existing.#{quoted_key} = imported.#{quoted_key}
        WHERE ROW(existing.*) IS DISTINCT FROM ROW(imported.*)
      )
    SQL
    raise "Existing #{table} rows differ from Oracle; refusing to merge snapshots" if conflict && !update

    if update
      assignments = connection.columns(table).map(&:name).excluding(key).map do |column|
        "#{connection.quote_column_name(column)} = imported.#{connection.quote_column_name(column)}"
      end
      connection.execute(<<~SQL) if assignments.any?
        UPDATE #{quoted_table} existing SET #{assignments.join(', ')}
        FROM #{temp_stage} imported
        WHERE existing.#{quoted_key} = imported.#{quoted_key} AND ROW(existing.*) IS DISTINCT FROM ROW(imported.*)
      SQL
    end

    connection.execute(<<~SQL)
      INSERT INTO #{quoted_table} SELECT imported.* FROM #{temp_stage} imported
      WHERE NOT EXISTS (SELECT 1 FROM #{quoted_table} existing WHERE existing.#{quoted_key} = imported.#{quoted_key})
    SQL
    connection.execute("DROP TABLE #{temp_stage}")
    count
  end

  def self.copy_value(value)
    case value
    when BigDecimal
      value.to_s("F")
    when Time, DateTime
      value.strftime("%Y-%m-%d %H:%M:%S")
    when String, Numeric, NilClass
      value
    else
      raise "Unsupported Oracle value type: #{value.class}"
    end
  end
  private_class_method :copy_value
end
