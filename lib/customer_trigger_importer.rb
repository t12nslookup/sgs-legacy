require_relative "sal_source_copy"

class CustomerTriggerImporter
  QUERIES = {
    "sal_client.trigger_sets" => "SELECT s.* FROM sal_client.trigger_sets s WHERE s.company_id = :company_id",
    "sal_client.trigger_values" => <<~SQL.squish
      SELECT v.* FROM sal_client.trigger_values v
      WHERE v.trigger_set_id IN (SELECT s.id FROM sal_client.trigger_sets s WHERE s.company_id = :company_id)
    SQL
  }.freeze

  def initialize(oracle, connection)
    @oracle = oracle
    @connection = connection
  end

  def import!(company_id)
    raise ArgumentError, "Provide a positive company ID" unless company_id.is_a?(Integer) && company_id.positive?

    @oracle.exec("SET TRANSACTION READ ONLY")
    begin
      cursor = @oracle.parse("SELECT COUNT(*) FROM sal.companies WHERE company_id = :company_id")
      cursor.bind_param(":company_id", company_id)
      cursor.exec
      raise "Customer not found in Oracle" unless cursor.fetch.first.to_i == 1
    ensure
      cursor&.close
    end

    @connection.transaction(requires_new: true) do
      @connection.execute("LOCK TABLE sal_client.trigger_sets, sal_client.trigger_values, public.customer_trigger_imports IN SHARE ROW EXCLUSIVE MODE")
      if @connection.select_value("SELECT EXISTS (SELECT 1 FROM public.customer_trigger_imports WHERE company_id = #{company_id})")
        raise "Customer trigger data has already been imported"
      end
      unless @connection.select_value("SELECT EXISTS (SELECT 1 FROM sal.companies WHERE company_id = #{company_id})")
        raise "Customer not found locally"
      end

      counts = QUERIES.to_h do |table, sql|
        cursor = @oracle.parse(sql)
        cursor.bind_param(":company_id", company_id)
        cursor.exec
        [ table, SalSourceCopy.merge!(cursor, @connection, table, stage: "customer_trigger_#{table.split('.').last}") ]
      ensure
        cursor&.close
      end
      @connection.execute("INSERT INTO public.customer_trigger_imports (company_id, extracted_at) VALUES (#{company_id}, CURRENT_TIMESTAMP)")
      counts
    end
  ensure
    @oracle.rollback
  end
end
