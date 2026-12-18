require_relative "sal_source_copy"

class SalSelectionImporter
  def initialize(oracle, connection)
    @oracle = oracle
    @connection = connection
  end

  def import!(source_ids, append: false)
    ids = source_ids.uniq
    kind = self.class::KIND
    raise ArgumentError, "Provide between 1 and 1000 positive #{kind} IDs" unless
      ids.length.between?(1, 1000) && ids.all? { |id| id.is_a?(Integer) && id.positive? }

    begin
      @oracle.exec("SET TRANSACTION READ ONLY")
      validate_source_selection!(ids)
      @connection.transaction(requires_new: true) do
        tables = queries.keys.map { |table| "sal.#{table.downcase}" }
        @connection.execute("LOCK TABLE #{tables.join(', ')} IN SHARE ROW EXCLUSIVE MODE")
        unless append
          tables.each do |table|
            raise "#{table} already contains data; refusing to replace it" if @connection.select_value("SELECT EXISTS (SELECT 1 FROM #{table})")
          end
        end

        counts = queries.to_h { |table, sql| [ table, import_table(table, sql, ids, append: append) ] }
        root_table = self.class::ROOT_TABLE.downcase
        root_id = self.class::ROOT_ID_COLUMN
        found = @connection.select_value("SELECT COUNT(*) FROM sal.#{root_table} WHERE #{root_id} IN (#{ids.join(', ')})").to_i
        raise "Not all selected #{kind}s were found in Oracle" unless found == ids.length

        after_import!(ids)
        counts
      end
    ensure
      @oracle.rollback
    end
  end

  private

  def queries
    self.class::QUERIES
  end

  def update_existing?
    false
  end

  def validate_source_selection!(_ids)
  end

  def after_import!(_ids)
  end

  def import_table(table, sql, ids, append:)
    bind_names = ids.each_index.map { |index| ":id#{index}" }
    cursor = @oracle.parse(format(sql, bind_names.join(", ")))
    ids.each_with_index { |id, index| cursor.bind_param(bind_names[index], id) }
    cursor.exec
    target = "sal.#{table.downcase}"
    if append
      SalSourceCopy.merge!(cursor, @connection, target, stage: "selection_stage_#{table.downcase}", update: update_existing?)
    else
      SalSourceCopy.copy!(cursor, @connection, target)
    end
  ensure
    cursor&.close
  end
end
