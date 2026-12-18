require "test_helper"

class ResultsTrendsTableTest < ActiveSupport::TestCase
  test "rejects oversized crosstabs before creating cells" do
    row = {
      "sample_id" => 1, "sample_number" => 1, "job_id" => 1,
      "date_logged_in" => Time.zone.parse("2024-01-01"), "full_test_name" => "Test"
    }
    search = ResultsTrendsSearch.new(ArchiveCustomer.new(company_id: 1))
    assert_raises(ResultsTrendsTable::TooManyCells) do
      ResultsTrendsTable.new("Food", "Food", [ row ], {}, search, max_cells: 1)
    end
  end
end
