class FakeOracle
  attr_reader :statements, :rolled_back

  class Cursor
    def initialize(rows)
      @rows = rows.map(&:dup)
    end

    def bind_param(*); end
    def exec; end
    def close; end

    def fetch_hash
      @rows.shift
    end
  end

  def initialize(results)
    @results = results
    @statements = []
  end

  def exec(sql)
    @statements << sql
  end

  def parse(sql)
    @statements << sql
    Cursor.new(@results.fetch(sql))
  end

  def rollback
    @rolled_back = true
  end
end
