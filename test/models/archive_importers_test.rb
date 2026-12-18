require "test_helper"
require_relative "../support/fake_oracle"

class ArchiveImportersTest < ActiveSupport::TestCase
  test "job import preserves sample/test relationships and replaces a previous snapshot" do
    data = {
      JobImporter::HEADER_SQL => [ { "ID" => 1, "JOB_ID" => 10, "ISSUE_NUMBER" => 2,
        "CUSTOMER_ID" => 40, "CUSTOMER_NAME" => "Report recipient", "CUSTOMER_BRANCH_ID" => 41 } ],
      JobImporter::SAMPLES_SQL => [ { "SOURCE_SAMPLE_ID" => 20, "SAMPLE_NUMBER" => "1" } ],
      JobImporter::TESTS_SQL => [
        { "SOURCE_SAMPLE_ID" => 20, "SOURCE_TEST_ID" => 30, "ANALYSIS" => "Group",
          "QUOTE_ITEM_ID" => 40, "GROUP_PLACEHOLDER" => BigDecimal("1") },
        { "SOURCE_SAMPLE_ID" => 20, "SOURCE_TEST_ID" => 31, "ANALYSIS" => "Lead",
          "QUOTE_ITEM_ID" => 41, "GROUP_PLACEHOLDER" => BigDecimal("0"),
          "ACCREDITATION_ID" => 5, "ACCREDITATION" => "UKAS" }
      ],
      JobImporter::COMPONENTS_SQL => [ { "QUOTE_ITEM_ID" => 40, "ANALYSIS" => "Lead",
        "LOD" => BigDecimal("0.2"), "DEFAULT_LOD" => BigDecimal("0.2"), "UNITS_TOP_NAME" => "mg",
        "UNITS_TOP_ID" => 10, "ACCREDITATION" => "UKAS" } ]
    }
    oracle = FakeOracle.new(data)
    assert_equal [ 1, 2 ], JobImporter.new(oracle).import!(1)
    job = JobSnapshot.find(1)
    assert job.analysis_details_imported?
    assert job.accreditation_imported?
    assert_equal 40, job.customer_id
    assert_equal "Report recipient", ArchiveCustomer.find(40).name
    assert job.job_samples.first.job_sample_tests.find_by!(source_test_id: 30).group_placeholder?
    lead = job.job_samples.first.job_sample_tests.find_by!(source_test_id: 31)
    assert_not lead.group_placeholder?
    assert_equal "UKAS", lead.accreditation
    assert_equal BigDecimal("0.2"), job.job_analysis_components.first.lod
    assert_equal "Lead", job.job_analysis_components.first.analysis
    assert_equal "SET TRANSACTION READ ONLY", oracle.statements.first
    assert oracle.rolled_back

    data[JobImporter::TESTS_SQL] = []
    data[JobImporter::COMPONENTS_SQL] = []
    JobImporter.new(FakeOracle.new(data)).import!(1)
    assert_equal 1, JobSample.count
    assert_equal 0, JobSampleTest.count
    assert_equal 0, JobAnalysisComponent.count

    data[JobImporter::HEADER_SQL].first["JOB_ID"] = 99
    data[JobImporter::TESTS_SQL] = [ { "SOURCE_SAMPLE_ID" => 999, "SOURCE_TEST_ID" => 30 } ]
    assert_raises(KeyError) { JobImporter.new(FakeOracle.new(data)).import!(1) }
    assert_equal 10, JobSnapshot.find(1).job_id
    assert_equal 1, JobSample.count
  end

  test "invoice import retains stored values and associated job references" do
    data = {
      InvoiceImporter::HEADER_SQL => [ { "ID" => 1, "INVOICE_NUMBER" => "42", "INVOICED_VALUE" => 10,
        "CUSTOMER_ID" => 40, "CUSTOMER_NAME" => "Invoice recipient", "CUSTOMER_BRANCH_ID" => 41 } ],
      InvoiceImporter::ITEMS_SQL => [ { "ID" => 2, "INVOICE_SNAPSHOT_ID" => 1, "QUANTITY" => 2, "VALUE" => BigDecimal("2.345") } ],
      InvoiceImporter::JOBS_SQL => [ { "JOBISSUE_ID" => 3, "JOB_ID" => 4, "ISSUE_NUMBER" => 1 } ]
    }
    oracle = FakeOracle.new(data)
    assert_equal [ 1, 1 ], InvoiceImporter.new(oracle).import!(1)
    invoice = InvoiceSnapshot.find(1)
    assert_equal 10, invoice.invoiced_value
    assert_equal 40, invoice.customer_id
    assert_equal "Invoice recipient", ArchiveCustomer.find(40).name
    assert_equal BigDecimal("4.70"), invoice.invoice_snapshot_items.first.line_total
    assert_equal 4, invoice.invoice_snapshot_jobs.first.job_id
    assert oracle.rolled_back
  end
end
