require_relative "sal_source_copy"

class SalReferenceImporter
  TABLES = %w[UNITS ACCREDITATION MATRIX TECHNIQUES TESTNAMES TESTS TESTS_AND_NAMES TRIVIAL_MATRIX].freeze

  def initialize(oracle, connection)
    @oracle = oracle
    @connection = connection
  end

  def import!
    @oracle.exec("SET TRANSACTION READ ONLY")
    @connection.transaction(requires_new: true) do
      tables = self.class::TABLES.map { |table| "sal.#{table.downcase}" }
      @connection.execute("LOCK TABLE #{tables.join(', ')} IN SHARE ROW EXCLUSIVE MODE")
      tables.each do |table|
        raise "#{table} already contains data; refusing to replace it" if @connection.select_value("SELECT EXISTS (SELECT 1 FROM #{table})")
      end

      counts = self.class::TABLES.to_h { |table| [ table, import_table(table) ] }
      validate_import!
      counts
    end
  ensure
    @oracle.rollback
  end

  private

  def validate_import!
  end

  def import_table(table)
    target = "sal.#{table.downcase}"
    cursor = @oracle.parse("SELECT * FROM SAL.#{table}")
    cursor.exec
    SalSourceCopy.copy!(cursor, @connection, target)
  ensure
    cursor&.close
  end
end
