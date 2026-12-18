require "bigdecimal"
require "time"

class OracleSchemaInventory
  OWNERS = "'SAL', 'SAL_CLIENT', 'SALDATA', 'SALTEST'".freeze

  QUERIES = {
    objects: <<~SQL,
      SELECT owner, object_name, object_type, status
        FROM all_objects
       WHERE owner IN (#{OWNERS})
         AND object_type IN ('TABLE', 'VIEW', 'MATERIALIZED VIEW', 'SYNONYM',
                             'PACKAGE', 'FUNCTION', 'PROCEDURE', 'TYPE', 'SEQUENCE')
       ORDER BY owner, object_type, object_name
    SQL
    tables: <<~SQL,
      SELECT owner, table_name, num_rows, last_analyzed, partitioned, temporary
        FROM all_tables
       WHERE owner IN (#{OWNERS})
       ORDER BY owner, table_name
    SQL
    columns: <<~SQL,
      SELECT owner, table_name, column_id, column_name, data_type, data_type_owner,
             data_length, data_precision, data_scale, nullable, char_used, char_length
        FROM all_tab_columns
       WHERE owner IN (#{OWNERS})
       ORDER BY owner, table_name, column_id
    SQL
    constraints: <<~SQL,
      SELECT c.owner, c.table_name, c.constraint_name, c.constraint_type,
             c.status, c.validated, c.deferrable, c.deferred, c.delete_rule,
             col.position, col.column_name, c.r_owner, c.r_constraint_name,
             parent.table_name AS referenced_table, parent_col.column_name AS referenced_column
        FROM all_constraints c
        LEFT JOIN all_cons_columns col
          ON col.owner = c.owner AND col.constraint_name = c.constraint_name
        LEFT JOIN all_constraints parent
          ON parent.owner = c.r_owner AND parent.constraint_name = c.r_constraint_name
        LEFT JOIN all_cons_columns parent_col
          ON parent_col.owner = parent.owner AND parent_col.constraint_name = parent.constraint_name
         AND parent_col.position = col.position
       WHERE c.owner IN (#{OWNERS}) AND c.constraint_type IN ('P', 'U', 'R', 'C')
       ORDER BY c.owner, c.table_name, c.constraint_name, col.position
    SQL
    indexes: <<~SQL,
      SELECT i.owner, i.table_owner, i.table_name, i.index_name, i.index_type, i.uniqueness,
             i.status, col.column_position, col.column_name, col.descend
        FROM all_indexes i
        LEFT JOIN all_ind_columns col
          ON col.index_owner = i.owner AND col.index_name = i.index_name
       WHERE i.table_owner IN (#{OWNERS})
       ORDER BY i.table_owner, i.table_name, i.owner, i.index_name, col.column_position
    SQL
    dependencies: <<~SQL
      SELECT owner, name, type, referenced_owner, referenced_name, referenced_type,
             referenced_link_name, dependency_type
        FROM all_dependencies
       WHERE owner IN (#{OWNERS})
       ORDER BY owner, type, name, referenced_owner, referenced_type, referenced_name
    SQL
  }.freeze

  def initialize(oracle)
    @oracle = oracle
  end

  def collect
    @oracle.exec("SET TRANSACTION READ ONLY")
    sections = QUERIES.transform_values { |sql| select_rows(sql) }
    { source: "Oracle", schemas: %w[SAL SAL_CLIENT SALDATA SALTEST], sections: sections }
  ensure
    @oracle.rollback
  end

  private

  def select_rows(sql)
    cursor = @oracle.parse(sql)
    cursor.exec
    rows = []
    while (row = cursor.fetch_hash)
      rows << row.transform_keys(&:downcase).transform_values do |value|
        case value
        when BigDecimal
          value.frac.zero? ? value.to_i : value.to_s("F")
        when Time
          value.iso8601
        else
          value
        end
      end
    end
    rows
  ensure
    cursor&.close
  end
end
